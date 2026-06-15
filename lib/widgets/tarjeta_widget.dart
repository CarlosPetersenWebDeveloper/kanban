// ============================================================
//  WIDGET: TarjetaWidget  (Sprint 3 arrastrable + Sprint 5 color)
//   1) Se muestra con una BANDA de color a la izquierda (si tiene).
//   2) Es ARRASTRABLE (LongPressDraggable): mantené presionado y movés.
//   3) Es ZONA DE SOLTAR (DragTarget): soltar otra encima la inserta acá.
//   - Tap normal = editar/borrar.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tarjeta.dart';
import '../providers/tablero_detalle_provider.dart';
import '../utils/paleta.dart';
import 'dialogos.dart';

class TarjetaWidget extends StatelessWidget {
  final Tarjeta tarjeta;
  final int indice;
  const TarjetaWidget({super.key, required this.tarjeta, required this.indice});

  @override
  Widget build(BuildContext context) {
    final colorBanda = colorDeTarjeta(tarjeta.color);

    final card = Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias, // para que la banda respete las esquinas
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: colorBanda ?? Colors.transparent,
              width: 6,
            ),
          ),
        ),
        child: ListTile(
          title: Text(tarjeta.titulo),
          subtitle: tarjeta.descripcion.isEmpty
              ? null
              : Text(
                  tarjeta.descripcion,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
          onTap: () => _acciones(context),
        ),
      ),
    );

    return DragTarget<Tarjeta>(
      onWillAcceptWithDetails: (d) => d.data.id != tarjeta.id,
      onAcceptWithDetails: (d) {
        context
            .read<TableroDetalleProvider>()
            .moverTarjeta(d.data, tarjeta.columnaId, indice);
      },
      builder: (context, candidatas, rechazadas) {
        final resaltar = candidatas.isNotEmpty;
        return Column(
          children: [
            // Línea que marca "acá se inserta" (animada).
            AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              height: resaltar ? 3 : 0,
              margin: EdgeInsets.only(bottom: resaltar ? 6 : 0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            LongPressDraggable<Tarjeta>(
              data: tarjeta,
              // Lo que flota pegado al dedo: la tarjeta con una leve inclinación.
              feedback: Transform.rotate(
                angle: 0.03,
                child: Material(
                  color: Colors.transparent,
                  child: SizedBox(width: 256, child: card),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.3, child: card),
              child: card,
            ),
          ],
        );
      },
    );
  }

  Future<void> _acciones(BuildContext context) async {
    final prov = context.read<TableroDetalleProvider>();

    final accion = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Editar'),
              onTap: () => Navigator.pop(context, 'editar'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Borrar'),
              onTap: () => Navigator.pop(context, 'borrar'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || accion == null) return;

    if (accion == 'editar') {
      final r = await editorTarjeta(context, tarjeta: tarjeta);
      if (!context.mounted || r == null) return; // por si salió del tablero
      prov.editarTarjeta(tarjeta, r.$1, r.$2, r.$3);
    } else if (accion == 'borrar') {
      final ok = await confirmar(
        context,
        titulo: 'Borrar tarjeta',
        mensaje: '¿Borrar "${tarjeta.titulo}"?',
      );
      if (!context.mounted) return; // por si salió del tablero
      if (ok) prov.borrarTarjeta(tarjeta);
    }
  }
}
