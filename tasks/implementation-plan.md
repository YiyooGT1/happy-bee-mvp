# Plan de Implementación — HappyBee MVP (CP-430-0)

Enfoque incremental y trazable bajo **Spec-Driven Development (SDD)**, manteniendo intacto lo reutilizable de la base previa sin eliminar archivos heredados sin confirmación previa.

---

## Fase 0 — Auditoría, Documentación SDD y Base Técnica (Completada)
- [x] **T0.1** Auditoría del workspace (`lib/`, `pubspec.yaml`, `android/`, `specs/`, configuración Firebase).
- [x] **T0.2** Creación de `requirements.md`, `specs/001`–`005`, `tasks/`, `docs/` y `assets/brand/brand-guidelines.md`.
- [x] **T0.3** Creación de `lib/theme/app_theme.dart` con paleta oficial y tipografía configurada.
- [x] **T0.4** Ajuste del flujo de autenticación hacia rol único **Apoderado** sin borrar archivos de Entrega 1.
- [x] **T0.5** Limpieza de referencias al proyecto Firebase expirado (`happybee-1b647`) dejando plantillas limpias y `firebase_storage` preparado en `pubspec.yaml`.
- [x] **T0.6** Creación de `firestore.rules`, `storage.rules` y endurecimiento de `.gitignore`.

---

## Fase 1 — Autenticación Completa, Alineación de Datos y Preparación de Marca (Completada en código)
- [x] **T1.1** Alineación al 100% entre `docs/database-model.md`, `firestore.rules`, `storage.rules` y los modelos/servicios.
- [x] **T1.2** Persistencia de sesión reactiva mediante `AuthGate` (`authStateChanges` + validación de `users/{uid}`), registro, login, logout y traducción clara de errores en español (`001-authentication.md`).
- [x] **T1.3** Preparación de `assets/brand/` en `pubspec.yaml`, `assets/fonts/README.md` y `HappyBeeBrandLogo`.
- [ ] **T1.4 (Manual en Firebase Console + CLI)** Crear proyecto Firebase, habilitar Auth (Email/Password), Cloud Firestore y Storage, ejecutar `flutterfire configure --platforms=android` y desplegar `firestore.rules` y `storage.rules`.

---

## Fase 2 — CRUD de Perfil Infantil (7–12 años) y Panel del Apoderado (Completada en código)
- [x] **T2.1** Implementado `ChildService` (crear, consultar/escuchar en tiempo real y actualizar en `children/{childId}` asociado a `apoderadoUid`).
- [x] **T2.2** Implementado `ChildProfileFormScreen` con validación estricta de edad (7–12 años) y catálogo oficial de avatares (`ChildAvatarCatalog`).
- [x] **T2.3** Integrado `ApoderadoDashboard` en tiempo real con selector de perfil infantil activo y edición/creación.

---

## Fase 3 — Sesión Guiada de Cepillado ~2 min con Barrido y Zonas (Completada en código)
- [x] **T3.1** Implementado `BrushingSessionCoordinator` y `BrushingSessionService` con `sessionId` reservado e idempotencia (`SetOptions(merge: true)`).
- [x] **T3.2** Implementada `BrushingSessionScreen` + `BrushingZoneGuide` con temporizador configurable (120 s por defecto + modo demo), 4 zonas secuenciales, animación de barrido, pausar/reanudar/finalizar y confirmación de salida.

---

## Fase 4 — Captura Aleatoria con Cámara Real y Storage (Completada en código)
- [x] **T4.1** Agregadas dependencias `camera` y `permission_handler` en `pubspec.yaml` y `<uses-permission android:name="android.permission.CAMERA"/>`.
- [x] **T4.2** Implementado `DeviceCameraEvidenceGateway` con solicitud explícita de permiso al SO, captura aleatoria real en sesión activa (`availableCameras`, `CameraController`, `takePicture`) y liberación segura de cámara.
- [x] **T4.3** Conectado `StorageService.uploadBrushingEvidence()` en `evidences/{apoderadoUid}/{childId}/{sessionId}.jpg` y manejo resiliente de `denied`/`failed` sin bloquear el guardado ni duplicar sesiones.

---

## Fase 5 — Historial de Cepillados, Métricas y Evidencia (Completada en código)
- [x] **T5.1** Integrado seguimiento en `ApoderadoDashboard` (total sesiones, completadas, con foto, último cepillado y vista previa reciente).
- [x] **T5.2** Implementada `BrushingHistoryScreen` y `BrushingSessionCard` con detalle modal y carga de fotografía desde Firebase Storage.

---

## Fase 6 — Verificación Final del MVP (CP-430-0)
- [x] **T6.1** Suite automatizada (`flutter analyze`, `flutter test`).
- [ ] **T6.2** Pruebas manuales en dispositivo Android físico tras vincular el nuevo proyecto Firebase.
- [ ] **T6.3** Revisión opcional de limpieza de archivos heredados de Entrega 1 previa confirmación.
