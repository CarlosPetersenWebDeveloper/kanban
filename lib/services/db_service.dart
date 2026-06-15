// ============================================================
//  SERVICIO: DbService
//  El "bibliotecario" de la base de datos local (sqflite).
//  Acá vive TODO lo que toca la base: abrirla, crear las 3 tablas
//  (tableros, columnas, tarjetas) y el CRUD de cada una.
//  Las pantallas/providers NUNCA tocan la base directo: le piden
//  a este servicio.
//
//  Lo NUEVO vs. finanzas: 3 tablas CONECTADAS con foreign keys y
//  ON DELETE CASCADE (borrás un tablero -> se borran solas sus
//  columnas y tarjetas).
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/tablero.dart';
import '../models/columna.dart';
import '../models/tarjeta.dart';

class DbService {
  // --- Singleton: una sola instancia para toda la app ---
  DbService._privado();
  static final DbService instancia = DbService._privado();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _abrirBase();
    return _db!;
  }

  Future<Database> _abrirBase() async {
    final ruta = join(await getDatabasesPath(), 'kanban.db');
    return openDatabase(
      ruta,
      version: 2, // subimos a 2 para agregar la columna 'color' a tarjetas
      // onConfigure corre cada vez que se abre la base: PRENDEMOS las
      // foreign keys (en SQLite vienen apagadas por defecto). Sin esto,
      // el ON DELETE CASCADE no funciona.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _crearTablas,
      onUpgrade: _migrar,
    );
  }

  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tableros (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        orden INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE columnas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tableroId INTEGER NOT NULL,
        nombre TEXT NOT NULL,
        orden INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (tableroId) REFERENCES tableros (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE tarjetas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        columnaId INTEGER NOT NULL,
        titulo TEXT NOT NULL,
        descripcion TEXT NOT NULL DEFAULT '',
        orden INTEGER NOT NULL DEFAULT 0,
        color INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (columnaId) REFERENCES columnas (id) ON DELETE CASCADE
      )
    ''');
  }

  // Migración: corre cuando la base existente tiene una versión vieja.
  // Carlos ya tiene la base en v1 (sin 'color'); al abrir con v2 le
  // AGREGAMOS la columna SIN borrar sus datos (ALTER TABLE ... ADD COLUMN).
  Future<void> _migrar(Database db, int desde, int hasta) async {
    if (desde < 2) {
      await db.execute(
        "ALTER TABLE tarjetas ADD COLUMN color INTEGER NOT NULL DEFAULT 0",
      );
    }
  }

  // ====================== TABLEROS ======================
  Future<List<Tablero>> obtenerTableros() async {
    final db = await database;
    final filas = await db.query('tableros', orderBy: 'orden, id');
    return filas.map(Tablero.fromMap).toList();
  }

  Future<Tablero> insertarTablero(Tablero t) async {
    final db = await database;
    final id = await db.insert('tableros', t.toMap());
    return t.copyWith(id: id); // devolvemos el tablero ya con su id
  }

  Future<void> actualizarTablero(Tablero t) async {
    final db = await database;
    await db.update('tableros', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<void> borrarTablero(int id) async {
    final db = await database;
    // Gracias al CASCADE, esto borra tambien sus columnas y tarjetas.
    await db.delete('tableros', where: 'id = ?', whereArgs: [id]);
  }

  // ====================== COLUMNAS (se usan desde el Sprint 2) ======================
  Future<List<Columna>> obtenerColumnas(int tableroId) async {
    final db = await database;
    final filas = await db.query('columnas',
        where: 'tableroId = ?', whereArgs: [tableroId], orderBy: 'orden, id');
    return filas.map(Columna.fromMap).toList();
  }

  Future<Columna> insertarColumna(Columna c) async {
    final db = await database;
    final id = await db.insert('columnas', c.toMap());
    return c.copyWith(id: id);
  }

  Future<void> actualizarColumna(Columna c) async {
    final db = await database;
    await db.update('columnas', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<void> borrarColumna(int id) async {
    final db = await database;
    await db.delete('columnas', where: 'id = ?', whereArgs: [id]);
  }

  // ====================== TARJETAS (se usan desde el Sprint 2) ======================
  Future<List<Tarjeta>> obtenerTarjetas(int columnaId) async {
    final db = await database;
    final filas = await db.query('tarjetas',
        where: 'columnaId = ?', whereArgs: [columnaId], orderBy: 'orden, id');
    return filas.map(Tarjeta.fromMap).toList();
  }

  Future<Tarjeta> insertarTarjeta(Tarjeta t) async {
    final db = await database;
    final id = await db.insert('tarjetas', t.toMap());
    return t.copyWith(id: id);
  }

  Future<void> actualizarTarjeta(Tarjeta t) async {
    final db = await database;
    await db.update('tarjetas', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<void> borrarTarjeta(int id) async {
    final db = await database;
    await db.delete('tarjetas', where: 'id = ?', whereArgs: [id]);
  }
}
