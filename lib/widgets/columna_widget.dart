// ============================================================
//  WIDGET: ColumnaWidget
//   - barrita de acento de color arriba (según su posición)
//   - usa colores del TEMA (colorScheme) -> funciona claro/oscuro
//   - ALTURA SEGÚN CONTENIDO: la columna crece con sus tarjetas
//     (Column con mainAxisSize.min). Tiene una altura MÍNIMA en
//     la zona de tarjetas para que soltar siga siendo cómodo.
//   - DragTarget para soltar tarjetas al final, con borde animado
//   - menú: Renombrar, Mover ←/→, Borrar
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/columna.dart';
import '../models/tarjeta.dart';
import '../providers/tablero_detalle_provider.dart';
import '../utils/paleta.dart';
import 'dialogos.dart';
import 'tarjeta_widget.dart';

class ColumnaWidget extends StatelessWidget {
  final Columna columna;
  final int indice;
  final int total;
  const ColumnaWidget({
    super.key,
    required this.columna,
    required this.indice,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TableroDetalleProvider>();
    final tarjetas = prov.tarjetasDe(columna.id!);
    final cs = Theme.of(context).colorScheme;
    final acento = acentoColumna(indice);

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      // mainAxisSize.min = la columna mide lo que miden sus hijos
      // (en vez de estirarse a toda la pantalla).
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barrita de color arriba.
          Container(height: 5, color: acento),

          // --- Header: nombre + contador (chip de color) + menú ---
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    columna.nombre,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: acento,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${tarjetas.length}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) => _menu(context, v),
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'renombrar', child: Text('Renombrar')),
                    if (indice > 0)
                      const PopupMenuItem(
                          value: 'izquierda', child: Text('Mover ←')),
                    if (indice < total - 1)
                      const PopupMenuItem(
                          value: 'derecha', child: Text('Mover →')),
                    const PopupMenuItem(
                        value: 'borrar', child: Text('Borrar columna')),
                  ],
                ),
              ],
            ),
          ),

          // --- Tarjetas (crecen con el contenido) + zona de soltar ---
          DragTarget<Tarjeta>(
            onWillAcceptWithDetails: (_) => true,
            onAcceptWithDetails: (d) {
              final destino = prov.tarjetasDe(columna.id!);
              context
                  .read<TableroDetalleProvider>()
                  .moverTarjeta(d.data, columna.id!, destino.length);
            },
            builder: (context, candidatas, rechazadas) {
              final resaltar = candidatas.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                padding: const EdgeInsets.all(6),
                // Altura mínima: aunque haya 0-1 tarjetas, queda una zona
                // cómoda para soltar otra tarjeta encima.
                constraints: const BoxConstraints(minHeight: 90),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: resaltar ? acento : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tarjetas.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: Text('Sin tarjetas',
                              style: TextStyle(color: Colors.grey)),
                        ),
                      ),
                    for (var i = 0; i < tarjetas.length; i++)
                      TarjetaWidget(tarjeta: tarjetas[i], indice: i),
                  ],
                ),
              );
            },
          ),

          // --- Agregar tarjeta ---
          Padding(
            padding: const EdgeInsets.all(4),
            child: TextButton.icon(
              onPressed: () => _agregarTarjeta(context),
              icon: const Icon(Icons.add),
              label: const Text('Agregar tarjeta'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _agregarTarjeta(BuildContext context) async {
    final prov = context.read<TableroDetalleProvider>();
    final r = await editorTarjeta(context);
    if (r == null) return;
    prov.crearTarjeta(columna.id!, r.$1, r.$2, r.$3);
  }

  Future<void> _menu(BuildContext context, String accion) async {
    final prov = context.read<TableroDetalleProvider>();
    if (accion == 'renombrar') {
      final nombre = await pedirTexto(
        context,
        titulo: 'Renombrar columna',
        inicial: columna.nombre,
        hint: 'Nombre de la columna',
      );
      if (nombre == null || nombre.isEmpty) return;
      prov.renombrarColumna(columna, nombre);
    } else if (accion == 'izquierda') {
      prov.moverColumna(columna, -1);
    } else if (accion == 'derecha') {
      prov.moverColumna(columna, 1);
    } else if (accion == 'borrar') {
      final ok = await confirmar(
        context,
        titulo: 'Borrar columna',
        mensaje:
            'Se borrará "${columna.nombre}" con todas sus tarjetas. ¿Seguro?',
      );
      if (ok) prov.borrarColumna(columna);
    }
  }
}
