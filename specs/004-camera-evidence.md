# Spec 004 — Captura Aleatoria con Cámara Real y Evidencia

- **Estado:** Implementada (MVP CP-430-0)
- **Requerimientos relacionados:** `RF-04`, `RF-05` (`RF-08`, `RF-05`), `RNF-01`, `RNF-02`, `RNF-04`
- **Dependencias:** `specs/003-brushing-experience.md`, Firebase Storage, Android Camera (`CAMERA` permission)

---

## 1. Objetivo
Capturar una fotografía real mediante la cámara del dispositivo en un instante aleatorio durante una sesión de cepillado activa para respaldar la evidencia del hábito en Firebase Storage, asegurando que la denegación de permisos o cualquier fallo técnico **nunca bloqueen el guardado de la sesión ni generen documentos duplicados**.

## 2. Reglas de Negocio y Diseño Técnico

### 2.1 Captura Aleatoria con Cámara Real en Sesión Activa
1. **Cámara real sin simulaciones:** Utiliza exclusivamente `camera` (`availableCameras()`, `CameraController`, `takePicture()`) y `permission_handler` (`Permission.camera`). Nunca usa imágenes precargadas ni archivos estáticos.
2. **Permiso explícito e informado:**
   - Declarado en `android/app/src/main/AndroidManifest.xml`: `<uses-permission android:name="android.permission.CAMERA"/>`.
   - Antes de iniciar la sesión activa, se informa al usuario que se solicitará la cámara para tomar una foto aleatoria durante el cepillado y se solicita el permiso del sistema operativo.
3. **Ventana aleatoria dentro de la sesión activa:**
   - Para cualquier `targetDurationSeconds`, se sortea `captureTriggerSecond` dentro de `[max(3, 20% de duración), min(duración - 3, 80% de duración)]` (por ejemplo `[24, 96]` para 120 s).
   - Se dispara **una sola vez por sesión** cuando `elapsedActiveSeconds >= captureTriggerSecond` y el estado es `active`.
   - Prioriza cámara frontal (`CameraLensDirection.front`), con respaldo a la primera cámara disponible; muestra brevemente la vista previa real mientras captura y libera el `CameraController` inmediatamente en `finally`.

### 2.2 Manejo Resiliente de Permiso Denegado y Fallos
| Situación | Acción del Sistema | `evidenceStatus` en Firestore | ¿Bloquea guardado? |
|---|---|---|---|
| Permiso concedido + foto real capturada + subida exitosa a Storage | Sube JPEG a `evidences/{apoderadoUid}/{childId}/{sessionId}.jpg` y guarda `evidenceUrl` + `evidenceStoragePath` | `captured` | **No** |
| Usuario deniega permiso (`denied` / `permanentlyDenied`) | Muestra aviso no bloqueante y la sesión continúa hasta finalizar | `denied` | **No** |
| Sin cámara disponible, error de hardware o fallo de red/Storage | Captura excepción, libera cámara, registra `evidenceErrorReason` resumido y continúa | `failed` | **No** |
| Sesión finalizada antes del segundo sorteado | Registra sesión sin captura pendiente | `not_triggered` | **No** |

### 2.3 Garantía de Idempotencia (Cero Sesiones Duplicadas)
1. `sessionId` reservado al iniciar la sesión (`BrushingSessionService.reserveSessionId()`).
2. `BrushingSessionCoordinator` evita reentradas al finalizar (`_hasSaved` / `_isSaving`) y persiste usando `doc(sessionId).set(payload, SetOptions(merge: true))`.

### 2.4 Seguridad en Firebase Storage
- Ruta: `evidences/{apoderadoUid}/{childId}/{sessionId}.jpg`.
- `storage.rules` restringe lectura/creación/actualización a `request.auth != null && request.auth.uid == apoderadoUid`, tipo `image/.*` y tamaño máximo 5 MB.
