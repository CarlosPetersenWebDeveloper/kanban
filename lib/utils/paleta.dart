// ============================================================
//  paleta.dart — los colores de la app en un solo lugar
//  Tener los colores centralizados acá (en vez de "a mano" por
//  todos lados) hace fácil cambiarlos después.
// ============================================================

import 'package:flutter/material.dart';

// --- Colores para las TARJETAS (el índice 0 = sin color) ---
const List<Color?> paletaTarjetas = [
  null, // 0: sin color
  Color(0xFFEF5350), // 1: rojo
  Color(0xFFFFA726), // 2: naranja
  Color(0xFFFFCA28), // 3: amarillo
  Color(0xFF66BB6A), // 4: verde
  Color(0xFF42A5F5), // 5: azul
  Color(0xFFAB47BC), // 6: morado
  Color(0xFFEC407A), // 7: rosa
];

// Devuelve el color de un índice, o null si es "sin color".
Color? colorDeTarjeta(int indice) =>
    (indice > 0 && indice < paletaTarjetas.length)
        ? paletaTarjetas[indice]
        : null;

// --- Acentos para los ENCABEZADOS de las columnas (según su posición) ---
const List<Color> acentosColumna = [
  Color(0xFF6C4DF6), // morado
  Color(0xFF00897B), // teal
  Color(0xFFEF6C00), // naranja
  Color(0xFFD81B60), // rosa
  Color(0xFF3949AB), // índigo
  Color(0xFF43A047), // verde
];

// El % hace que "dé la vuelta" si hay más columnas que colores.
Color acentoColumna(int indice) => acentosColumna[indice % acentosColumna.length];
