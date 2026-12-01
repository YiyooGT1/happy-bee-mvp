# Plan de Pruebas — HappyBee MVP (CP-430-0)

## 1. Estrategia de Verificación
1. **Análisis estático y compilación:** `flutter pub get`, `flutter analyze`, `flutter test`.
2. **Pruebas unitarias y de widgets:** validadores de formularios, cálculo y rango etario (7–12 años), máquina de estados de 4 zonas / 120 s, garantía de idempotencia por `sessionId`.
3. **Pruebas funcionales en dispositivo físico Android:** necesarias para validar cámara real, solicitud y denegación de permisos en tiempo de ejecución, persistencia en Firestore y subida a Firebase Storage.
4. **Pruebas de reglas de seguridad:** verificación en Firebase Emulator / Console de aislamiento por `apoderadoUid`.

---

## 2. Matriz de Casos de Prueba

| ID | Módulo | Escenario | Resultado Esperado | Tipo |
|---|---|---|---|---|
| **TC-AUTH-01** | Auth (`001`) | Registro de Apoderado con campos válidos | Crea usuario en Firebase Auth y documento en `users/{uid}` con `rol: "apoderado"` | Integración |
| **TC-AUTH-02** | Auth (`001`) | Correo inválido o contraseñas no coincidentes | Bloquea envío y muestra mensaje de error claro | Widget / Unit |
| **TC-AUTH-03** | Auth (`001`) | Login con credenciales inválidas | Muestra `"Credenciales inválidas. Revisa tu correo y contraseña."` | Integración |
| **TC-AUTH-04** | Auth (`001`) | Cierre de sesión desde `ApoderadoDashboard` | Ejecuta `signOut()` y navega a `WelcomeScreen` sin retorno atrás | Integración |
| **TC-CHILD-01** | Perfil Infantil (`002`) | Crear perfil con edad de 7 años y 12 años (límites válidos) | Guarda documento en `children` con `apoderadoUid == auth.uid` | Integración / Unit |
| **TC-CHILD-02** | Perfil Infantil (`002`) | Intentar crear perfil con 6 años o 13 años | Bloquea guardado y muestra `"El niño debe tener entre 7 y 12 años de edad."` | Widget / Unit |
| **TC-BRUSH-01** | Sesión Cepillado (`003`) | Completar sesión guiada de 120 s | Recorre 4 zonas de 30 s con técnica de barrido y guarda 1 documento en `brushing_sessions` | Integración / Widget |
| **TC-BRUSH-02** | Sesión Cepillado (`003`) | Pausar y reanudar durante Zona 2 | Temporizador conserva zona/segundos y continúa al reanudar | Widget / Unit |
| **TC-BRUSH-03** | Sesión Cepillado (`003`) | Cancelar sesión antes de completar | Libera recursos y no guarda sesión completada | Integración |
| **TC-CAM-01** | Cámara Real (`004`) | Permiso concedido durante sesión activa en dispositivo físico | Dispara captura aleatoria con cámara real, sube JPG a Storage y guarda `evidenceStatus: "captured"` | E2E Dispositivo |
| **TC-CAM-02** | Cámara Real (`004`) | Permiso de cámara denegado por usuario | Muestra aviso no bloqueante, completa 120 s y guarda **1 único documento** con `evidenceStatus: "denied"` | E2E Dispositivo |
| **TC-CAM-03** | Cámara Real (`004`) | Fallo de red / modo avión al subir evidencia a Storage | No bloquea guardado de sesión; registra **1 único documento** con `evidenceStatus: "failed"` | E2E Dispositivo |
| **TC-CAM-04** | Idempotencia (`004`) | Doble evento de finalización o reintento de guardado | `sessionId` pre-generado impide creación de un segundo documento en Firestore | Unit / Integración |
| **TC-HIST-01** | Panel e Historial (`005`) | Consultar historial del niño seleccionado | Lista sesiones ordenadas descendentemente por fecha mostrando duración, zonas y estado | Integración |
| **TC-HIST-02** | Panel e Historial (`005`) | Abrir detalle de sesión `captured` y sesión `denied` | Muestra foto desde Storage en `captured` y mensaje limpio sin crash en `denied` | Integración |
| **TC-SEC-01** | Seguridad (`Rules`) | Apoderado B intenta leer/escribir `children` o `evidences` de Apoderado A | Firestore y Storage rechazan la operación con `PERMISSION_DENIED` | Reglas Firebase |
