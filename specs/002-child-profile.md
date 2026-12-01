# Spec 002 — Gestión de Perfil Infantil (7 a 12 años)

- **Estado:** Implementada (MVP CP-430-0)
- **Requerimientos relacionados:** `RF-02`, `RNF-01`
- **Dependencias:** `specs/001-authentication.md`, Cloud Firestore (`children/{childId}`)

---

## 1. Objetivo
Permitir que el apoderado autenticado cree, consulte, seleccione y actualice el perfil de sus hijos/as o pupilos de **7 a 12 años** dentro de su propia cuenta, validando estrictamente edad y avatar sin requerir credenciales propias para el menor.

## 2. Alcance y Reglas de Negocio
1. **Propiedad exclusiva:** Todo perfil infantil pertenece al apoderado autenticado mediante el campo obligatorio `apoderadoUid` (`FirebaseAuth.currentUser.uid`). También se almacena `apoderadoEmail` como referencia informativa.
2. **Campos del perfil infantil (`children/{childId}`):**
   - `apoderadoUid` (`String`, obligatorio, inmutable)
   - `apoderadoEmail` (`String`, obligatorio)
   - `nombre` (`String`, obligatorio)
   - `apellido` (`String`, obligatorio)
   - `fechaNacimiento` (`String` `YYYY-MM-DD`, obligatorio)
   - `edad` (`int`, calculada desde `fechaNacimiento`)
   - `sexo` (`String`: `Masculino` / `Femenino`)
   - `avatar` (`String`, obligatorio; clave del catálogo oficial HappyBee)
   - `createdAt` (`String`, ISO-8601 UTC)
   - `updatedAt` (`String`, ISO-8601 UTC)
3. **Validación estricta de rango etario (7–12 años):**
   - Al seleccionar la fecha de nacimiento, se calcula la edad exacta respecto a la fecha actual.
   - Si `edad < 7` o `edad > 12`, el sistema bloquea el guardado tanto en la UI como en `ChildService` y `firestore.rules`, mostrando: `"El niño debe tener entre 7 y 12 años de edad."`
4. **Validación obligatoria de avatar:**
   - El apoderado debe seleccionar un avatar del catálogo cerrado HappyBee (`bee_happy`, `bee_explorer`, `bee_star`, `bee_sunny`, `bee_sport`, `bee_reader`).
   - `ChildProfileModel.isValidAvatar(avatar)` y `firestore.rules` rechazan valores vacíos o fuera del catálogo.
5. **Operaciones MVP:**
   - **Crear** perfil infantil desde `ApoderadoDashboard` -> `ChildProfileFormScreen`.
   - **Consultar / Listar en tiempo real** perfiles infantiles vinculados (`where('apoderadoUid', isEqualTo: uid)`).
   - **Seleccionar** un perfil infantil como activo en el panel.
   - **Actualizar** datos del perfil infantil (manteniendo validación de 7–12 años, avatar válido y `apoderadoUid` inmutable).

## 3. Reglas de Seguridad (Firestore)
- `read`: solo si `request.auth != null && resource.data.apoderadoUid == request.auth.uid`.
- `create`: solo si `request.auth != null && request.resource.data.apoderadoUid == request.auth.uid && edad >= 7 && edad <= 12 && avatar válido`.
- `update`: solo si `request.auth != null && resource.data.apoderadoUid == request.auth.uid && request.resource.data.apoderadoUid == resource.data.apoderadoUid && edad >= 7 && edad <= 12 && avatar válido`.
- `delete`: solo si `request.auth != null && resource.data.apoderadoUid == request.auth.uid`.

## 4. Criterios de Aceptación (Gherkin)

### CA-002.1 — Creación válida de perfil infantil con avatar
- **Dado que** un apoderado autenticado abre `ChildProfileFormScreen`,
- **Cuando** ingresa nombre, apellido, sexo, fecha de nacimiento con edad entre 7 y 12 años y selecciona un avatar válido,
- **Entonces** se crea el documento en `children` con `apoderadoUid` igual al `uid` del apoderado y aparece en `ApoderadoDashboard`.

### CA-002.2 — Bloqueo fuera de rango etario o sin avatar válido
- **Dado que** el apoderado selecciona una fecha de nacimiento correspondiente a 6 años o 13 años (o un avatar inválido),
- **Cuando** intenta guardar el perfil infantil,
- **Entonces** el sistema impide el guardado en Firestore y muestra el mensaje de validación correspondiente.

### CA-002.3 — Actualización de perfil infantil existente
- **Dado que** el apoderado abre la edición de un perfil infantil existente,
- **Cuando** modifica nombre, fecha de nacimiento (dentro de 7–12 años), sexo o avatar y guarda,
- **Entonces** se actualiza el mismo documento `children/{childId}` preservando `apoderadoUid` y `createdAt` y actualizando `updatedAt`.

### CA-002.4 — Aislamiento entre apoderados
- **Dado que** existen perfiles infantiles de distintos apoderados en Firestore,
- **Cuando** el apoderado A consulta sus perfiles infantiles,
- **Entonces** solo recibe y puede modificar los documentos donde `apoderadoUid == uid_A`.
