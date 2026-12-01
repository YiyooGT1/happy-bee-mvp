# Guía de Instalación y Vinculación de Firebase — HappyBee MVP

Esta guía describe cómo configurar el entorno local y vincular un **nuevo proyecto de Firebase** (Auth, Firestore y Storage) en reemplazo del proyecto anterior ya expirado (`happybee-1b647`).

---

## 1. Requisitos Previos
- **Flutter SDK** (`>= 3.47`, Dart `>= 3.13`)
- **Android Studio / Android SDK** (JDK 17, dispositivo físico Android recomendado para probar la cámara real)
- **Node.js** + **Firebase CLI** (`npm install -g firebase-tools`)
- **FlutterFire CLI** (`dart pub global activate flutterfire_cli`)

---

## 2. Crear y Configurar el Nuevo Proyecto Firebase
1. Ingresa a [Firebase Console](https://console.firebase.google.com/) y crea un nuevo proyecto (ej. `happybee-mvp`).
2. En **Authentication -> Sign-in method**, habilita el proveedor **Correo electrónico / contraseña** (`Email/Password`).
3. En **Firestore Database**, crea la base de datos en la región deseada (modo producción).
4. En **Storage**, habilita Firebase Storage.

---

## 3. Archivos a Reemplazar al Vincular el Proyecto Nuevo
Al vincular el proyecto nuevo, deben reemplazarse exactamente estos archivos de configuración:

1. **`lib/firebase_options.dart`** (generado automáticamente por FlutterFire CLI con el nuevo `projectId`, `apiKey`, `appId`, `messagingSenderId`, `storageBucket`).
2. **`android/app/google-services.json`** (descargado desde Firebase Console para el paquete `com.example.happy_bee`, o generado automáticamente por FlutterFire CLI).
3. **`firebase.json`** (actualizado por `flutterfire configure` con el nuevo `projectId` y `appId`, conservando las rutas `firestore.rules` y `storage.rules`).

### Comando recomendado (automático)
Desde la raíz del proyecto (`c:\Proyectos\happy_bee`):

```bash
firebase login
flutterfire configure --platforms=android
```

> Asegúrate de conservar las secciones `"firestore"` y `"storage"` en `firebase.json` para poder desplegar las reglas de seguridad.

---

## 4. Desplegar Reglas de Seguridad
Una vez vinculado el proyecto en `firebase.json`:

```bash
firebase deploy --only firestore:rules,storage
```

---

## 5. Fuentes y Recursos de Marca (Opcional para UI completa)
Cuando cuentes con los archivos tipográficos oficiales:
1. Coloca `Louis George Cafe Bold.ttf` y `Heatwood.ttf` en `assets/fonts/`.
2. Descomenta/registra la sección `fonts:` en `pubspec.yaml` con los nombres de familia exactos `Louis George Cafe Bold` y `Heatwood` (ya referenciados en `lib/theme/app_theme.dart`).

---

## 6. Verificación Local
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
