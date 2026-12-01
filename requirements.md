# Requerimientos del Sistema — HappyBee MVP (CP-430-0)

## 1. Propósito y Alcance del MVP

**HappyBee** es una aplicación móvil Android desarrollada en **Flutter** y **Firebase** orientada a fomentar el hábito correcto de cepillado dental en niños y niñas de **7 a 12 años**, supervisado por su **apoderado**.

Este documento reemplaza y consolida la especificación base hacia el alcance estricto del **MVP de la evaluación CP-430-0**, bajo metodología **Spec-Driven Development (SDD)**.

### 1.1 Dentro del Alcance (In-Scope)
- **Rol único autenticado: Apoderado** (registro, inicio de sesión, cierre de sesión y perfil del apoderado).
- **Gestión de perfil infantil (7–12 años)** vinculado al apoderado propietario (`apoderadoUid`).
- **Sesión guiada de cepillado (~2 minutos / 120 segundos)** con técnica de **barrido** y recorrido por **4 zonas bucales**.
- **Captura aleatoria con cámara real en sesión activa**, subida segura a Firebase Storage y manejo resiliente de permiso denegado o fallo sin bloquear el guardado ni duplicar sesiones.
- **Panel del apoderado e historial de cepillados** con estado de evidencia.
- **Identidad visual HappyBee** (colores corporativos, colores de marca y tipografía oficial).

### 1.2 Fuera del Alcance (Out-of-Scope)
- Inicio de sesión independiente para rol **Niño/Alumno** o módulo/panel de **Dentista** (archivos heredados de la Entrega 1 permanecen inactivos en el repositorio hasta confirmación de limpieza).
- Diagnóstico clínico o análisis por visión computacional/IA de las fotografías capturadas.
- Mensajería/chat entre apoderado y odontólogo.
- Tienda virtual, monedas complejas, notificaciones push remotas o soporte multiplataforma iOS/Web en producción.

---

## 2. Requerimientos Funcionales (RF)

| ID | Título | Descripción | Spec Asociada |
|---|---|---|---|
| **RF-01** | **Autenticación exclusiva de Apoderado** | El sistema debe permitir el registro e inicio de sesión mediante correo y contraseña en Firebase Auth exclusivamente para el rol `apoderado`, persistiendo su ficha en Cloud Firestore (`users/{uid}`). | [001-authentication.md](specs/001-authentication.md) |
| **RF-02** | **Gestión del Perfil Infantil (7–12 años)** | El apoderado autenticado debe poder crear, listar, seleccionar y actualizar perfiles infantiles asociados a su `uid`, validando estrictamente que la edad calculada a partir de la fecha de nacimiento esté entre **7 y 12 años**. | [002-child-profile.md](specs/002-child-profile.md) |
| **RF-03** | **Sesión Guiada de Cepillado (~2 min)** | El sistema debe ofrecer una sesión guiada de **120 segundos** dividida en **4 zonas bucales** de 30 segundos cada una, indicando visualmente la técnica de **barrido**, el progreso y el tiempo restante. | [003-brushing-experience.md](specs/003-brushing-experience.md) |
| **RF-04** | **Captura Aleatoria con Cámara Real** | Durante una sesión de cepillado en estado activo, el sistema debe disparar en un momento aleatorio una captura real con la cámara del dispositivo (sin archivos mock ni estáticos) y subir la imagen a Firebase Storage. | [004-camera-evidence.md](specs/004-camera-evidence.md) |
| **RF-05** | **Resiliencia e Idempotencia de Guardado** | Si el permiso de cámara es denegado o falla la cámara/subida a Storage, el sistema no debe bloquear el término ni el guardado de la sesión, y debe registrar exactamente **un único documento** por sesión (`sessionId` idempotente) con el estado de evidencia correspondiente. | [004-camera-evidence.md](specs/004-camera-evidence.md) |
| **RF-06** | **Panel del Apoderado e Historial** | El panel principal del apoderado debe permitir seleccionar el perfil infantil activo, iniciar una nueva sesión de cepillado y consultar el historial ordenado de sesiones realizadas con su fecha, duración, zonas completadas y estado/vista de evidencia. | [005-brushing-history.md](specs/005-brushing-history.md) |

---

## 3. Requerimientos No Funcionales (RNF)

| ID | Categoría | Descripción |
|---|---|---|
| **RNF-01** | **Privacidad y Seguridad (Menores)** | Todo acceso a Cloud Firestore y Firebase Storage debe exigir autenticación válida (`request.auth != null`) y restringir lectura/escritura exclusivamente al apoderado propietario (`apoderadoUid == request.auth.uid`). |
| **RNF-02** | **Integridad y No Duplicación** | Cada sesión iniciada genera un identificador único (`sessionId`) antes del guardado para asegurar escrituras idempotentes en `brushing_sessions/{sessionId}`. |
| **RNF-03** | **Usabilidad Infantil y Accesibilidad** | La interfaz de cepillado debe ser clara, legible y atractiva para niños de 7 a 12 años, respetando la guía de marca HappyBee (`assets/brand/brand-guidelines.md`) y contrastes adecuados. |
| **RNF-04** | **Plataforma Objetivo** | Aplicación optimizada para **Android** (`minSdk` compatible con Flutter y cámara real), probada en dispositivo físico para validación de hardware de cámara. |
| **RNF-05** | **Gestión de Credenciales** | Ninguna llave privada, keystore, archivo de cuenta de servicio o credencial sensible debe quedar expuesta en el control de versiones (`.gitignore`). |
| **RNF-06** | **Trazabilidad SDD** | Todo cambio funcional debe estar respaldado por su especificación en `specs/`, plan de tareas en `tasks/` y casos de prueba en `tasks/test-plan.md`. |

---

## 4. Matriz de Trazabilidad SDD

| Requerimiento | Especificación | Plan de Implementación | Plan de Pruebas |
|---|---|---|---|
| RF-01 | `specs/001-authentication.md` | `tasks/implementation-plan.md` (Fases 0, 1) | `tasks/test-plan.md` (`TC-AUTH-*`) |
| RF-02 | `specs/002-child-profile.md` | `tasks/implementation-plan.md` (Fase 2) | `tasks/test-plan.md` (`TC-CHILD-*`) |
| RF-03 | `specs/003-brushing-experience.md` | `tasks/implementation-plan.md` (Fase 3) | `tasks/test-plan.md` (`TC-BRUSH-*`) |
| RF-04, RF-05 | `specs/004-camera-evidence.md` | `tasks/implementation-plan.md` (Fase 4) | `tasks/test-plan.md` (`TC-CAM-*`) |
| RF-06 | `specs/005-brushing-history.md` | `tasks/implementation-plan.md` (Fases 2, 5) | `tasks/test-plan.md` (`TC-HIST-*`) |
| RNF-01, RNF-05 | `docs/database-model.md` | `tasks/implementation-plan.md` (Fases 0, 1) | `tasks/test-plan.md` (`TC-SEC-*`) |
