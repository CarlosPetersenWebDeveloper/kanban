// ============================================================
//  PROVIDER: TemaProvider (ChangeNotifier)
//  Guarda si la app está en modo claro u oscuro y avisa para
//  redibujar. Lo lee el MaterialApp (en main.dart) para elegir
//  el tema, y el botón sol/luna del Home lo cambia.
// ============================================================

import 'package:flutter/material.dart';

class TemaProvider extends ChangeNotifier {
  ThemeMode _modo = ThemeMode.light;
  ThemeMode get modo => _modo;
  bool get esOscuro => _modo == ThemeMode.dark;

  void alternar() {
    _modo = esOscuro ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
