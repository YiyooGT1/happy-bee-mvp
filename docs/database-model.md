# Modelo de Datos y Seguridad — HappyBee MVP (CP-430-0)

Documento alineado al 100% con `firestore.rules`, `storage.rules` y los modelos Dart (`UserModel`, `ChildProfileModel`, `BrushingSessionModel`).

---

## 1. Cloud Firestore

```mermaid
erDiagram
    USERS ||--o{ CHILDREN : "administra (apoderadoUid)"
    USERS ||--o{ BRUSHING_SESSIONS : "supervisa (apoderadoUid)"
    CHILDREN ||--o{ BRUSHING_SESSIONS : "realiza (childId)"

    USERS {
        string uid PK
        string nombre
        string apellido
        string email
        string rol
        string rut
        string telefono
        string fechaRegistro
    }

    CHILDREN {
        string childId PK
        string apoderadoUid FK
        string apoderadoEmail
        string nombre
        string apellido
        string fechaNacimiento
        int edad
        string sexo
        string avatar
        string createdAt
        string updatedAt
    }

    BRUSHING_SESSIONS {
        string sessionId PK
        string apoderadoUid FK
        string childId FK
        int durationSeconds
        int targetDurationSeconds
        int zonesCompleted
        string technique
        string sessionStatus
        string evidenceStatus
        string evidenceStoragePath
        string evidenceUrl
        string evidenceErrorReason
        string startedAt
        string completedAt
    }
```

### 1.1 Colección `users/{uid}`
Almacena la cuenta del **apoderado** autenticado en Firebase Auth (`rol` fijo `"apoderado"` en el MVP).

| Campo | Tipo | Obligatorio | Descripción |
|---|---|---|---|
| `nombre` | `String` | Sí | Nombre del apoderado |
| `apellido` | `String` | Sí | Apellido del apoderado |
| `email` | `String` | Sí | Correo electrónico de acceso |
| `rol` | `String` | Sí | Valor `"apoderado"` en el MVP |
| `rut` | `String` | Sí | Documento de identificación del apoderado |
| `telefono` | `String` | Sí | Teléfono de contacto |
| `fechaRegistro` | `String` | Sí | Fecha/hora ISO-8601 UTC |

### 1.2 Colección `children/{childId}`
Perfiles infantiles (7 a 12 años) administrados exclusivamente por el apoderado propietario.

| Campo | Tipo | Obligatorio | Descripción |
|---|---|---|---|
| `apoderadoUid` | `String` | Sí | `uid` del apoderado propietario (usado en Security Rules) |
| `apoderadoEmail` | `String` | Sí | Correo del apoderado propietario |
| `nombre` | `String` | Sí | Nombre del niño/a |
| `apellido` | `String` | Sí | Apellido del niño/a |
| `fechaNacimiento` | `String` | Sí | Formato `YYYY-MM-DD` |
| `edad` | `int` | Sí | Edad calculada (validada estrictamente entre **7 y 12**) |
| `sexo` | `String` | Sí | `"Masculino"` o `"Femenino"` |
| `avatar` | `String` | Sí | Identificador de avatar infantil (`bee_happy`, `bee_explorer`, `bee_star`, `bee_sunny`, `bee_sport`, `bee_reader`) |
| `createdAt` | `String` | Sí | Fecha/hora ISO-8601 UTC de creación |
| `updatedAt` | `String` | Sí | Fecha/hora ISO-8601 UTC de última actualización |

### 1.3 Colección `brushing_sessions/{sessionId}`
Registro único e idempotente por cada sesión guiada finalizada. El `sessionId` se preasigna en memoria antes del guardado y se escribe con `doc(sessionId).set(..., SetOptions(merge: true))`.

| Campo | Tipo | Obligatorio | Descripción |
|---|---|---|---|
| `apoderadoUid` | `String` | Sí | `uid` del apoderado propietario |
| `childId` | `String` | Sí | ID del perfil infantil en `children` |
| `durationSeconds` | `int` | Sí | Duración real cepillada en segundos |
| `targetDurationSeconds` | `int` | Sí | Duración configurada (`120` por defecto; ej. `20`/`40` en modo demo) |
| `zonesCompleted` | `int` | Sí | Zonas completadas (`0` a `4`) |
| `technique` | `String` | Sí | `"barrido"` |
| `sessionStatus` | `String` | Sí | `"completed"` (completó la duración objetivo) o `"ended_early"` (finalizada antes) |
| `evidenceStatus` | `String` | Sí | `"captured"`, `"denied"`, `"failed"` o `"not_triggered"` |
| `evidenceStoragePath` | `String?` | No | Ruta en Firebase Storage cuando `evidenceStatus == "captured"` |
| `evidenceUrl` | `String?` | No | URL de descarga cuando `evidenceStatus == "captured"` |
| `evidenceErrorReason` | `String?` | No | Resumen del fallo cuando `evidenceStatus == "failed"` |
| `startedAt` | `String` | Sí | Fecha/hora ISO-8601 UTC de inicio de la sesión |
| `completedAt` | `String` | Sí | Fecha/hora ISO-8601 UTC de término/guardado |

### 1.4 Índice Compuesto Recomendado (Firestore)
La consulta del historial filtra por `apoderadoUid` y `childId` (ordenado en cliente por `completedAt` descendente para evitar bloqueo si aún no se crea índice compuesto), y opcionalmente soporta el índice:
- Colección: `brushing_sessions`
- Campos: `apoderadoUid` (`ASC`), `childId` (`ASC`), `completedAt` (`DESC`)

---

## 2. Firebase Storage
- **Estructura de ruta:** `evidences/{apoderadoUid}/{childId}/{sessionId}.jpg` (generada por `StorageService.buildEvidencePath`).
- **Restricciones (`storage.rules`):**
  - `read`: solo si `request.auth != null && request.auth.uid == apoderadoUid`.
  - `create, update`: solo si `request.auth != null && request.auth.uid == apoderadoUid`, `request.resource != null`, `request.resource.size <= 5 * 1024 * 1024` (5 MB) y `request.resource.contentType.matches('image/.*')`.
  - `delete`: denegado (`false`) para preservar trazabilidad de evidencias.

---

## 3. Reglas de Seguridad (`firestore.rules` y `storage.rules`)
- Principio de menor privilegio: denegar todo por defecto (`allow read, write: if false;`).
- `users/{userId}`: solo `request.auth.uid == userId` puede leer/crear/actualizar su documento, con `rol == 'apoderado'` inmutable.
- `children/{childId}`: solo `apoderadoUid == request.auth.uid` puede leer/crear/actualizar/eliminar, validando `edad` entera entre 7 y 12 y `avatar` dentro del catálogo permitido.
- `brushing_sessions/{sessionId}`: solo `apoderadoUid == request.auth.uid` puede leer/crear/actualizar, verificando además que el `childId` exista y pertenezca al mismo `apoderadoUid`.
