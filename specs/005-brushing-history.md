# Spec 005 — Panel del Apoderado e Historial de Cepillados

- **Estado:** Implementada (MVP CP-430-0)
- **Requerimientos relacionados:** `RF-06` (`RF-26`), `RNF-01`, `RNF-03`
- **Dependencias:** `specs/001-authentication.md`, `specs/002-child-profile.md`, `specs/003-brushing-experience.md`, `specs/004-camera-evidence.md`

---

## 1. Objetivo
Proveer al apoderado un panel centralizado para gestionar el perfil infantil activo, iniciar sesiones guiadas de cepillado, visualizar métricas básicas de seguimiento y revisar el historial persistente de cepillados junto con el estado o fotografía de evidencia.

## 2. Alcance y Reglas de Negocio

### 2.1 Panel del Apoderado (`ApoderadoDashboard`)
1. **Persistencia al reabrir:** `AuthGate` restaura la sesión autenticada y `ApoderadoDashboard` sincroniza en tiempo real perfiles (`children`) y sesiones (`brushing_sessions`) desde Cloud Firestore.
2. **Selector y gestión de perfil infantil:** Lista de niños vinculados al `apoderadoUid` con avatar, nombre, edad (7–12 años), creación y edición.
3. **Métricas básicas de seguimiento para el niño seleccionado:**
   - Total de sesiones registradas.
   - Sesiones completadas (`sessionStatus == 'completed'`).
   - Evidencias capturadas (`evidenceStatus == 'captured'`).
   - Fecha/hora del último cepillado.
4. **Resumen reciente y acciones:**
   - `[ Iniciar cepillado guiado ]` -> `BrushingSessionScreen`.
   - `[ Ver historial completo ]` -> `BrushingHistoryScreen`.
   - Vista previa de las últimas sesiones en el panel.

### 2.2 Historial de Cepillados (`BrushingHistoryScreen`)
1. **Consulta en Firestore:** `BrushingSessionService.watchSessionsByChild(apoderadoUid, childId)` ordenado descendentemente por `completedAt`.
2. **Información visible por registro:**
   - Fecha y hora local (`dd/MM/yyyy HH:mm`).
   - Duración cepillada vs objetivo (`02:00 / 02:00`) y zonas (`4/4 zonas`).
   - Estado de sesión (`Completada` / `Finalizada antes`).
   - Badge de estado de evidencia (`Evidencia capturada`, `Permiso denegado`, `Sin captura (error)`, `Sin captura`).
3. **Detalle de sesión:**
   - Al tocar una sesión, muestra resumen completo y carga la fotografía real desde Firebase Storage (`evidenceUrl` o `StorageService.getEvidenceDownloadUrl(evidenceStoragePath)`) si `evidenceStatus == 'captured'`, o muestra el estado/motivo de forma segura si no hubo foto.
