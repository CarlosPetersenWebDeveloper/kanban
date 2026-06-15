# 🗂️ Kanban

App móvil (Flutter) para organizar tareas con tableros estilo Kanban: creá tableros, armá tus columnas (Por hacer, Haciendo, Hecho…) y movés las tarjetas entre ellas **arrastrándolas**. Todo queda guardado en el teléfono.

Proyecto de portafolio — desarrollado con Flutter + Dart.

## Características

* Crear, renombrar y 🗑️ borrar **tableros** (deslizá para eliminar, con confirmación).
* **Columnas** personalizables dentro de cada tablero: crear, renombrar, borrar y reordenar (mover ← / →).
* **Tarjetas** con título, descripción y color: crear, editar y borrar.
* ⭐ **Arrastrar y soltar** (drag & drop) tarjetas entre columnas y reordenarlas — hecho a mano con `Draggable` / `DragTarget`.
* Guardado local con **SQLite**: tableros, columnas y tarjetas siguen ahí aunque cierres la app (datos relacionados con *foreign keys* y borrado en cascada).
* 🎨 Color por tarjeta (banda lateral) y acento de color por columna.
* 🌙 Modo **claro / oscuro**.
* Animaciones suaves (transiciones de pantalla, resaltado al arrastrar).
* Las columnas **crecen según sus tarjetas** y el tablero scrollea en ambas direcciones.
* 🇨🇷 Interfaz en español.

## Tecnologías

* Flutter / Dart
* Provider — manejo de estado
* sqflite — base de datos local
* path — ruta del archivo de la base
* Material 3 — tema claro/oscuro

## Arquitectura

Código organizado en capas dentro de `lib/`:

```
lib/
├── models/       # Tablero, Columna, Tarjeta (modelos de datos)
├── services/     # DbService (acceso a SQLite: 3 tablas con relaciones)
├── providers/    # TableroProvider, TableroDetalleProvider, TemaProvider (estado)
├── screens/      # Home (tableros) y Tablero (columnas + tarjetas)
├── widgets/      # ColumnaWidget, TarjetaWidget y diálogos reutilizables
└── utils/        # Paleta de colores
```

Las pantallas nunca tocan la base directo: le piden al Provider, que usa el DbService. El estado es reactivo con `ChangeNotifier` + `notifyListeners()`. Los datos son **jerárquicos** (un tablero tiene columnas, una columna tiene tarjetas) y se guardan con *foreign keys* + borrado en cascada, así que al borrar un tablero se borran solas sus columnas y tarjetas.

## Cómo correr

```
flutter pub get
flutter run
```

Requiere Flutter 3.41+ y un emulador o dispositivo Android.

Para generar el APK de instalación:

```
flutter build apk --release
```

## Capturas del proyecto

_(Agregá acá tus capturas: la lista de tableros, un tablero con sus columnas, el drag & drop y el modo oscuro.)_

## Autor

Carlos

* GitHub: CarlosPetersenWebDeveloper
