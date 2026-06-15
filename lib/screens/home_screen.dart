// ============================================================
//  PANTALLA: HomeScreen  (Sprint 5 pulido)
//  Lista de tableros + botón de MODO CLARO/OSCURO (sol/luna,
//  animado) + transición suave al abrir un tablero + tarjetas
//  con avatar de color.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tablero.dart';
import '../providers/tablero_provider.dart';
import '../providers/tema_provider.dart';
import '../utils/paleta.dart';
import '../widgets/dialogos.dart';
import 'tablero_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tableros'),
        actions: [
          // Botón sol/luna: cambia el tema con una animación de giro.
          Consumer<TemaProvider>(
            builder: (context, tema, _) => IconButton(
              tooltip: tema.esOscuro ? 'Modo claro' : 'Modo oscuro',
              onPressed: () => context.read<TemaProvider>().alternar(),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: anim,
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Icon(
                  tema.esOscuro ? Icons.light_mode : Icons.dark_mode,
                  key: ValueKey(tema.esOscuro),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _dialogoTablero(context),
        icon: const Icon(Icons.add),
        label: const Text('Tablero'),
      ),
      body: Consumer<TableroProvider>(
        builder: (context, prov, _) {
          if (prov.cargando) {
            return const Center(child: CircularProgressIndicator());
          }
          if (prov.tableros.isEmpty) {
            return const _Vacio();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: prov.tableros.length,
            itemBuilder: (context, i) {
              final tablero = prov.tableros[i];
              return Dismissible(
                key: ValueKey(tablero.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) => confirmar(
                  context,
                  titulo: 'Borrar tablero',
                  mensaje:
                      'Se borrará "${tablero.nombre}" con todas sus columnas y tarjetas. ¿Seguro?',
                ),
                onDismissed: (_) =>
                    context.read<TableroProvider>().borrarTablero(tablero),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: acentoColumna(tablero.id ?? i),
                      child: const Icon(Icons.dashboard, color: Colors.white),
                    ),
                    title: Text(tablero.nombre),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Renombrar',
                      onPressed: () => _dialogoTablero(context, tablero: tablero),
                    ),
                    onTap: () => _abrirTablero(context, tablero),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Navega al tablero con una transición suave (fade + leve subida).
  void _abrirTablero(BuildContext context, Tablero tablero) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, anim, __) => TableroScreen(tablero: tablero),
        transitionsBuilder: (_, anim, __, child) {
          final curva = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curva,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
                  .animate(curva),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _dialogoTablero(BuildContext context, {Tablero? tablero}) async {
    final prov = context.read<TableroProvider>();
    final editar = tablero != null;
    final nombre = await pedirTexto(
      context,
      titulo: editar ? 'Renombrar tablero' : 'Nuevo tablero',
      inicial: tablero?.nombre ?? '',
      hint: 'Nombre del tablero',
    );
    if (nombre == null || nombre.isEmpty) return;
    if (editar) {
      prov.renombrarTablero(tablero, nombre);
    } else {
      prov.crearTablero(nombre);
    }
  }
}

// Pantalla cuando no hay tableros todavía.
class _Vacio extends StatelessWidget {
  const _Vacio();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.dashboard_customize_outlined, size: 72, color: Colors.grey),
          SizedBox(height: 16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'No tenés tableros todavía.\nTocá "Tablero" para crear el primero.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
