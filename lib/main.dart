// ============================================================
//  main.dart -> arranque de la app.
//  Ahora usamos MultiProvider para tener DOS providers globales:
//   - TableroProvider: la lista de tableros.
//   - TemaProvider: el modo claro/oscuro.
//  El MaterialApp lee el TemaProvider para elegir el tema, y
//  define dos paletas (clara y oscura) a partir de un color semilla.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/tablero_provider.dart';
import 'providers/tema_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TableroProvider()..cargarTableros(),
        ),
        ChangeNotifierProvider(create: (_) => TemaProvider()),
      ],
      child: const KanbanApp(),
    ),
  );
}

class KanbanApp extends StatelessWidget {
  const KanbanApp({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<TemaProvider>();
    const semilla = Color(0xFF6C4DF6); // morado vibrante = más vida

    return MaterialApp(
      title: 'Kanban',
      debugShowCheckedModeBanner: false,
      themeMode: tema.modo,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: semilla),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: semilla,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
