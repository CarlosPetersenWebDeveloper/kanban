// ============================================================
//  MODELO: Tablero
//  Es el "pizarrón" completo (ej: "Trabajo", "Personal").
//  Dentro tendrá columnas, y dentro de las columnas, tarjetas.
//
//  - id: lo asigna la base de datos. Es null hasta que se guarda
//        (por eso "int?"). Como el número de una factura: no lo
//        tenés hasta que la caja te lo da.
//  - orden: la posición del tablero en la lista (0, 1, 2...).
// ============================================================

class Tablero {
  final int? id;
  final String nombre;
  final int orden;

  Tablero({this.id, required this.nombre, this.orden = 0});

  // toMap: convierte el objeto en un Map para guardarlo en sqflite.
  // (sqflite habla en "mapas" clave->valor, no en objetos Dart.)
  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id, // si es null, dejamos que la base lo genere
        'nombre': nombre,
        'orden': orden,
      };

  // fromMap: el camino inverso, de una fila de la base a un objeto.
  factory Tablero.fromMap(Map<String, dynamic> m) => Tablero(
        id: m['id'] as int?,
        nombre: m['nombre'] as String,
        orden: (m['orden'] as int?) ?? 0,
      );

  // copyWith: hace una copia cambiando solo lo que le pasás.
  // Útil porque nuestros objetos son inmutables (campos "final").
  Tablero copyWith({int? id, String? nombre, int? orden}) => Tablero(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        orden: orden ?? this.orden,
      );
}
