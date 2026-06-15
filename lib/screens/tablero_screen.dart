// ============================================================
//  PANTALLA: TableroScreen
//  Un tablero abierto: columnas en scroll horizontal. Ahora las
//  columnas CRECEN según sus tarjetas (no toda la pantalla), así
//  que el tablero scrollea en las DOS direcciones:
//   - vertical: cuando una columna es más alta que la pantalla.
//   - horizontal: cuando hay muchas columnas.
//  El Row con crossAxisAlignment.start alinea todas arriba.
//
//  Si el tablero está vacío, muestra un estado con botón para
//  crear la primera columna.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tablero.dart';
import '../providers/tablero_detalle_provider.dart';
import '../widgets/columna_widget.dart';
import '../widgets/dialogos.dart';

class TableroScreen extends StatelessWidget {
  final Tablero tablero;
  const TableroScreen({super.key, required this.tablero});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TableroDetalleProvider(tablero.id!)..cargar(),
      child: Scaffold(
        appBar: AppBar(title: Text(tablero.nombre)),
        body: Consumer<TableroDetalleProvider>(
          builder: (context, prov, _) {
            if (prov.cargando) {
              return const Center(child: CircularProgressIndicator());
            }
            if (prov.columnas.isEmpty) {
              return _SinColumnas(onCrear: () => _crearColumna(context));
            }
            // Doble scroll: vertical por fuera, horizontal por dentro.
            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              padding: const EdgeInsets.all(12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < prov.columnas.length; i++)
                      ColumnaWidget(
                        columna: prov.columnas[i],
                        indice: i,
                        total: prov.columnas.length,
                      ),
                    _BotonAgregarColumna(onCrear: () => _crearColumna(context)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _crearColumna(BuildContext context) async {
    final prov = context.read<TableroDetalleProvider>();
    final nombre = await pedirTexto(
      context,
      titulo: 'Nueva columna',
      hint: 'Ej: Por hacer',
    );
    if (nombre == null || nombre.isEmpty) return;
    prov.crearColumna(nombre);
  }
}

// Estado vacío (sin columnas).
class _SinColumnas extends StatelessWidget {
  final VoidCallback onCrear;
  const _SinColumnas({required this.onCrear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.view_column_outlined, size: 72, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Este tablero está vacío.',
              style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onCrear,
            icon: const Icon(Icons.add),
            label: const Text('Agregar columna'),
          ),
        ],
      ),
    );
  }
}

// Botón al final de las columnas para crear una nueva.
class _BotonAgregarColumna extends StatelessWidget {
  final VoidCallback onCrear;
  const _BotonAgregarColumna({required this.onCrear});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: OutlinedButton.icon(
          onPressed: onCrear,
          icon: const Icon(Icons.add),
          label: const Text('Agregar columna'),
        ),
      ),
    );
  }
}
