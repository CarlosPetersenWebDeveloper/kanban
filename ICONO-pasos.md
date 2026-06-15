# 🎨 Ícono de la app — pasos para aplicarlo

Ya están listos los 2 PNG en `assets/icon/`:
- `app_icon.png` → ícono completo (fondo morado + columnas).
- `app_icon_foreground.png` → versión transparente para los íconos "adaptativos" de Android moderno.

Usamos el paquete **flutter_launcher_icons**, que genera todos los tamaños solo.

## Pasos (en la terminal, dentro de `kanban_app/`)

1. Instalar el paquete (solo para desarrollo):
   ```bat
   flutter pub add dev:flutter_launcher_icons
   ```

2. Pegá este bloque al final de tu `pubspec.yaml` (sin indentación, pegado a la izquierda):
   ```yaml
   flutter_launcher_icons:
     android: true
     ios: false
     image_path: "assets/icon/app_icon.png"
     adaptive_icon_background: "#6C4DF6"
     adaptive_icon_foreground: "assets/icon/app_icon_foreground.png"
     min_sdk_android: 21
   ```

3. (Recomendado) Declará la carpeta de assets en la sección `flutter:` del `pubspec.yaml`:
   ```yaml
   flutter:
     uses-material-design: true
     assets:
       - assets/icon/
   ```

4. Generá los íconos:
   ```bat
   flutter pub get
   dart run flutter_launcher_icons
   ```

5. **Reinstalá la app** (`flutter run`). El ícono nuevo se ve al reinstalar (no con hot reload).

🍎 **Qué es esto:** Android necesita el ícono en un montón de tamaños distintos (uno por densidad de pantalla). En vez de hacerlos a mano, `flutter_launcher_icons` toma tu PNG grande y genera todos. El "adaptativo" es el ícono que Android recorta en círculo/cuadrado redondeado según el teléfono.

> Si te da error de versión de `min_sdk_android`, fijate el valor en `android/app/build.gradle` (campo `minSdk`) y poné ese mismo número.
