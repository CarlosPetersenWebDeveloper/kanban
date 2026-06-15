// ============================================================
//  PROVIDER: TableroProvider (ChangeNotifier)
//  La "memoria viva" de la lista de tableros. Guarda los tableros
//  en memoria y avisa a la pantalla (notifyListeners) cada vez que
//  cambian. Habla con la base a través del DbService.
//
//  En el Sprint 1 solo maneja TABLEROS. En el Sprint 2 sumaremos
//  el estado de columnas y tarjetas (probablemente en otro provider).
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/tablero.dart';
import '../services/db_service.dart';

class TableroProvider extends ChangeNotifier {
  final _db = DbService.instancia;

  List<Tablero> _tableros = [];
  List<Tablero> get tableros => _tableros;

  bool _cargando = false;
  bool get cargando => _cargando;

  // Carga inicial desde la base (se llama al arrancar la app).
  Future<void> cargarTableros() async {
    _cargando = true;
    notifyListeners();
    _tableros = await _db.obtenerTableros();
    _cargando = false;
    notifyListeners();
  }

  Future<void> crearTablero(String nombre) async {
    // El nuevo va al final -> su 'orden' es la cantidad actual.
    final nuevo = Tablero(nombre: nombre, orden: _tableros.length);
    final guardado = await _db.insertarTablero(nuevo);
    _tableros = [..._tableros, guardado];
    notifyListeners();
  }

  Future<void> renombrarTablero(Tablero t, String nuevoNombre) async {
    final actualizado = t.copyWith(nombre: nuevoNombre);
    await _db.actualizarTablero(actualizado);
    _tableros = [
      for (final x in _tableros) (x.id == t.id) ? actualizado : x,
    ];
    notifyListeners();
  }

  Future<void> borrarTablero(Tablero t) async {
    await _db.borrarTablero(t.id!);
    _tableros = _tableros.where((x) => x.id != t.id).toList();
    notifyListeners();
  }
}
