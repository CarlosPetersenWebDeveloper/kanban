// ============================================================
//  PROVIDER: TableroDetalleProvider (ChangeNotifier)
//  El estado de UN tablero abierto: sus columnas y, por cada
//  columna, sus tarjetas. Se crea al entrar a un tablero y se
//  destruye al salir (lo provee el TableroScreen).
//
//  Estructura del estado:
//   - _columnas: la lista de columnas (en orden).
//   - _tarjetasPorColumna: un mapa columnaId -> sus tarjetas.
//     (Como casilleros: cada columna tiene su casillero de tarjetas.)
//
//  En el Sprint 3 sumaremos moverTarjeta() para el drag & drop.
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/columna.dart';
import '../models/tarjeta.dart';
import '../services/db_service.dart';

class TableroDetalleProvider extends ChangeNotifier {
  final int tableroId;
  final _db = DbService.instancia;

  TableroDetalleProvider(this.tableroId);

  List<Columna> _columnas = [];
  List<Columna> get columnas => _columnas;

  final Map<int, List<Tarjeta>> _tarjetasPorColumna = {};
  // Devuelve las tarjetas de una columna (lista vacía si no tiene).
  List<Tarjeta> tarjetasDe(int columnaId) => _tarjetasPorColumna[columnaId] ?? [];

  bool _cargando = false;
  bool get cargando => _cargando;

  // Carga las columnas del tablero y las tarjetas de cada una.
  Future<void> cargar() async {
    _cargando = true;
    notifyListeners();

    _columnas = await _db.obtenerColumnas(tableroId);
    _tarjetasPorColumna.clear();
    for (final col in _columnas) {
      _tarjetasPorColumna[col.id!] = await _db.obtenerTarjetas(col.id!);
    }

    _cargando = false;
    notifyListeners();
  }

  // ===================== COLUMNAS =====================
  Future<void> crearColumna(String nombre) async {
    final nueva = Columna(
      tableroId: tableroId,
      nombre: nombre,
      orden: _columnas.length, // va al final
    );
    final guardada = await _db.insertarColumna(nueva);
    _columnas = [..._columnas, guardada];
    _tarjetasPorColumna[guardada.id!] = [];
    notifyListeners();
  }

  Future<void> renombrarColumna(Columna c, String nombre) async {
    final actualizada = c.copyWith(nombre: nombre);
    await _db.actualizarColumna(actualizada);
    _columnas = [for (final x in _columnas) (x.id == c.id) ? actualizada : x];
    notifyListeners();
  }

  Future<void> borrarColumna(Columna c) async {
    await _db.borrarColumna(c.id!); // CASCADE borra sus tarjetas en la base
    _columnas = _columnas.where((x) => x.id != c.id).toList();
    _tarjetasPorColumna.remove(c.id);
    notifyListeners();
  }

  // ===================== TARJETAS =====================
  Future<void> crearTarjeta(
      int columnaId, String titulo, String descripcion, int color) async {
    final lista = tarjetasDe(columnaId);
    final nueva = Tarjeta(
      columnaId: columnaId,
      titulo: titulo,
      descripcion: descripcion,
      orden: lista.length, // al final de su columna
      color: color,
    );
    final guardada = await _db.insertarTarjeta(nueva);
    _tarjetasPorColumna[columnaId] = [...lista, guardada];
    notifyListeners();
  }

  Future<void> editarTarjeta(
      Tarjeta t, String titulo, String descripcion, int color) async {
    final actualizada =
        t.copyWith(titulo: titulo, descripcion: descripcion, color: color);
    await _db.actualizarTarjeta(actualizada);
    final lista = tarjetasDe(t.columnaId);
    _tarjetasPorColumna[t.columnaId] = [
      for (final x in lista) (x.id == t.id) ? actualizada : x,
    ];
    notifyListeners();
  }

  Future<void> borrarTarjeta(Tarjeta t) async {
    await _db.borrarTarjeta(t.id!);
    final lista = tarjetasDe(t.columnaId);
    _tarjetasPorColumna[t.columnaId] = lista.where((x) => x.id != t.id).toList();
    notifyListeners();
  }

  // ===================== MOVER (Sprint 3 y 4) =====================
  // Mueve una tarjeta a [columnaDestinoId] en la posición [indiceDestino].
  // Sirve tanto para pasarla de columna como para reordenarla en la misma.
  Future<void> moverTarjeta(
    Tarjeta tarjeta,
    int columnaDestinoId,
    int indiceDestino,
  ) async {
    final origenId = tarjeta.columnaId;

    final origen = List<Tarjeta>.from(tarjetasDe(origenId));
    final idxOrigen = origen.indexWhere((t) => t.id == tarjeta.id);
    if (idxOrigen == -1) return;

    // 1) Calculamos la posición final.
    var idx = indiceDestino;
    // Si es la MISMA columna y la sacamos de antes del destino, corremos 1
    // (porque al sacarla, todos los de abajo subieron una posición).
    if (origenId == columnaDestinoId && idxOrigen < indiceDestino) {
      idx -= 1;
    }
    // Si cae exactamente en el mismo lugar, no hay nada que mover
    // (evitamos un guardado innecesario en la base).
    if (origenId == columnaDestinoId && idx == idxOrigen) return;

    // 2) La sacamos de su columna actual.
    origen.removeAt(idxOrigen);

    final movida = tarjeta.copyWith(columnaId: columnaDestinoId);

    // 3) La insertamos donde corresponde.
    if (origenId == columnaDestinoId) {
      if (idx < 0) idx = 0;
      if (idx > origen.length) idx = origen.length;
      origen.insert(idx, movida);
      _tarjetasPorColumna[columnaDestinoId] = origen;
    } else {
      final destino = List<Tarjeta>.from(tarjetasDe(columnaDestinoId));
      if (idx < 0) idx = 0;
      if (idx > destino.length) idx = destino.length;
      destino.insert(idx, movida);
      _tarjetasPorColumna[origenId] = origen;
      _tarjetasPorColumna[columnaDestinoId] = destino;
    }

    // 4) Guardamos el nuevo orden/columna en la base.
    await _reindexarYGuardar(origenId);
    if (origenId != columnaDestinoId) {
      await _reindexarYGuardar(columnaDestinoId);
    }
    notifyListeners();
  }

  // Recorre una columna y, si una tarjeta quedó con mal 'orden' o 'columnaId',
  // la corrige en memoria y en la base. Así el orden persiste al reabrir.
  Future<void> _reindexarYGuardar(int columnaId) async {
    final lista = tarjetasDe(columnaId);
    for (var i = 0; i < lista.length; i++) {
      final t = lista[i];
      if (t.orden != i || t.columnaId != columnaId) {
        final actualizada = t.copyWith(columnaId: columnaId, orden: i);
        lista[i] = actualizada;
        await _db.actualizarTarjeta(actualizada);
      }
    }
    _tarjetasPorColumna[columnaId] = lista;
  }

  // Mueve una columna a la izquierda (-1) o derecha (+1) y guarda el orden.
  Future<void> moverColumna(Columna columna, int direccion) async {
    final i = _columnas.indexWhere((c) => c.id == columna.id);
    final j = i + direccion;
    if (i == -1 || j < 0 || j >= _columnas.length) return;

    final lista = List<Columna>.from(_columnas);
    final tmp = lista[i];
    lista[i] = lista[j];
    lista[j] = tmp;
    _columnas = lista;

    // Reasignamos el 'orden' (0,1,2...) y guardamos los que cambiaron.
    for (var k = 0; k < _columnas.length; k++) {
      if (_columnas[k].orden != k) {
        final actualizada = _columnas[k].copyWith(orden: k);
        _columnas[k] = actualizada;
        await _db.actualizarColumna(actualizada);
      }
    }
    notifyListeners();
  }
}
