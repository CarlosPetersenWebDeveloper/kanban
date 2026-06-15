# 📦 Generar el APK para tu teléfono

## Antes de empezar (checklist rápido)
- [ ] (Opcional) Si querés el **ícono propio** en el APK, corré primero los pasos de `ICONO-pasos.md`. Si no, el APK sale con el ícono de Flutter.
- [ ] Que la app corra bien con `flutter run`.

---

## Paso 1 — Compilar el APK (release)

En la terminal, **dentro de `kanban_app/`**:

```bat
flutter build apk --release
```

🍎 `--release` = la versión **optimizada y rápida** (no la lenta de debug). La primera vez tarda un par de minutos: es normal.

---

## Paso 2 — Dónde quedó el APK

Al terminar, la terminal te muestra la ruta. Es:

```
build\app\outputs\flutter-apk\app-release.apk
```

Ese archivo **es tu app**.

---

## Paso 3 — Pasarlo al teléfono

Cualquiera de estas sirve:
- **Cable USB:** copiá el `app-release.apk` a la memoria del teléfono.
- **Nube / chat:** subilo a Google Drive, Telegram o mandátelo por correo, y descargalo en el teléfono.

---

## Paso 4 — Instalarlo en el teléfono

1. Abrí el archivo `app-release.apk` (desde el explorador de archivos o la descarga).
2. Android te va a avisar que es de **"origen desconocido"** → te manda a un ajuste para **permitir instalar apps de esta fuente**. Activalo y volvé.
3. Tocá **Instalar**.

> Es normal y seguro: es **tu** app. Android lo pide solo porque no viene de la Play Store.

---

## Notas y trampas típicas 🍎

- **¿Necesito una "firma" especial (keystore)?** **No**, para tu teléfono no. Flutter firma el APK con una llave de prueba automáticamente y se instala sin problema. La firma propia solo hace falta para **subir a la Play Store**.

- **"App no instalada" en el teléfono:** suele pasar si ya tenías la app puesta antes (por ejemplo desde `flutter run`) con otra firma. **Solución:** desinstalá la versión anterior y reinstalá.
  ⚠️ **Ojo:** desinstalar **borra los datos** del Kanban (tableros y tarjetas viven en la base local del teléfono). Si tenés datos que querés conservar, sacales una foto antes.

- **APK más liviano (opcional):** `flutter build apk` hace **un** archivo que sirve para cualquier teléfono (incluye todas las arquitecturas, pesa más). Si lo querés más chico:
  ```bat
  flutter build apk --split-per-abi
  ```
  Genera varios; instalás el `app-arm64-v8a-release.apk` (sirve para la mayoría de teléfonos modernos).

- **Atajo si tenés el teléfono por USB** (con **depuración USB** activada en Opciones de desarrollador): saltás los pasos 2-4 con:
  ```bat
  flutter install
  ```
  (compila —si hace falta— e instala directo en el teléfono conectado).

---

## Si algo falla
Copiá el mensaje de error y lo vemos juntos (lo registramos en `04 - Errores y Fixes/`). Los típicos son de Gradle/SDK de Android la primera vez.
