// ============================================================
//  MODELO: Columna
//  Es una "lista" dentro de un tablero (ej: "Por hacer",
//  "Haciendo", "Hecho"). Pertenece a UN tablero.
//
//  - tableroId: la "flecha" (foreign key) que dice a qué tablero
//               pertenece. Es el hilo que la conecta con su padre.
//  - orden: su posición de izquierda a derecha en el tablero.
// ============================================================

class Columna {
  final int? id;
  final int tableroId;
  final String nombre;
  final int orden;

  Columna({
    this.id,
    required this.tableroId,
    required this.nombre,
    this.orden = 0,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'tableroId': tableroId,
        'nombre': nombre,
        'orden': orden,
      };

  factory Columna.fromMap(Map<String, dynamic> m) => Columna(
        id: m['id'] as int?,
        tableroId: m['tableroId'] as int,
        nombre: m['nombre'] as String,
        orden: (m['orden'] as int?) ?? 0,
      );

  Columna copyWith({int? id, int? tableroId, String? nombre, int? orden}) =>
      Columna(
        id: id ?? this.id,
        tableroId: tableroId ?? this.tableroId,
        nombre: nombre ?? this.nombre,
        orden: orden ?? this.orden,
      );
}
