// ============================================================
//  MODELO: Tarjeta
//  Una "tarjetita" de tarea dentro de una columna.
//
//  NUEVO (Sprint 5): campo 'color' = un índice de la paleta
//  (ver utils/paleta.dart). 0 = sin color. Lo guardamos como un
//  número en la base; la UI lo traduce a un color real.
// ============================================================

class Tarjeta {
  final int? id;
  final int columnaId;
  final String titulo;
  final String descripcion;
  final int orden;
  final int color; // índice en la paleta (0 = sin color)

  Tarjeta({
    this.id,
    required this.columnaId,
    required this.titulo,
    this.descripcion = '',
    this.orden = 0,
    this.color = 0,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'columnaId': columnaId,
        'titulo': titulo,
        'descripcion': descripcion,
        'orden': orden,
        'color': color,
      };

  factory Tarjeta.fromMap(Map<String, dynamic> m) => Tarjeta(
        id: m['id'] as int?,
        columnaId: m['columnaId'] as int,
        titulo: m['titulo'] as String,
        descripcion: (m['descripcion'] as String?) ?? '',
        orden: (m['orden'] as int?) ?? 0,
        color: (m['color'] as int?) ?? 0,
      );

  Tarjeta copyWith({
    int? id,
    int? columnaId,
    String? titulo,
    String? descripcion,
    int? orden,
    int? color,
  }) =>
      Tarjeta(
        id: id ?? this.id,
        columnaId: columnaId ?? this.columnaId,
        titulo: titulo ?? this.titulo,
        descripcion: descripcion ?? this.descripcion,
        orden: orden ?? this.orden,
        color: color ?? this.color,
      );
}
