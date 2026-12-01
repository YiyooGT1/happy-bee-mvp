# Spec 001 — Autenticación Exclusiva de Apoderado

- **Estado:** Implementada (MVP CP-430-0)
- **Requerimientos relacionados:** `RF-01`, `RNF-01`
- **Dependencias:** Firebase Authentication (`Email/Password`), Cloud Firestore (`users/{uid}`)

---

## 1. Objetivo
Garantizar que únicamente un usuario con rol **Apoderado** pueda registrarse, mantener su sesión persistida, iniciar sesión, consultar su perfil y cerrar sesión dentro del MVP de HappyBee, eliminando del flujo activo la selección de roles heredada (`nino`, `dentista`).

## 2. Alcance y Reglas de Negocio
1. **Rol único en MVP:** Todo registro nuevo asigna automáticamente `rol = "apoderado"`.
2. **Persistencia de sesión (`AuthGate`):**
   - Al abrir la app, `AuthGate` escucha `FirebaseAuth.authStateChanges()`.
   - Si existe usuario autenticado, consulta `users/{uid}` en Cloud Firestore.
   - Si `rol == "apoderado"`, abre directamente `ApoderadoDashboard`.
   - Si no existe sesión activa, presenta `WelcomeScreen`.
   - Si una cuenta heredada posee un rol distinto a `apoderado`, cierra la sesión e informa que el MVP solo habilita acceso de Apoderado.
3. **Campos del registro de Apoderado:**
   - `nombre` (obligatorio, no vacío)
   - `apellido` (obligatorio, no vacío)
   - `rut` (obligatorio, no vacío, mínimo 7 caracteres)
   - `telefono` (obligatorio, no vacío, mínimo 8 dígitos/caracteres)
   - `email` (obligatorio, formato de correo válido)
   - `password` y `confirmPassword` (mínimo 6 caracteres, ambas deben coincidir)
4. **Persistencia en Firestore:** Al crearse la cuenta en Firebase Auth, se crea el documento `users/{uid}` con `rol: 'apoderado'` y `fechaRegistro` en formato ISO-8601 UTC. Si falla la escritura en Firestore tras crear el usuario Auth, se intenta revertir el usuario recién creado para evitar cuentas huérfanas.
5. **Inicio de sesión y manejo de errores:**
   - Autentica con `FirebaseAuth.signInWithEmailAndPassword(email, password)`.
   - Traduce códigos `FirebaseAuthException` a mensajes claros en español (`invalid-credential`, `user-not-found`, `wrong-password`, `invalid-email`, `email-already-in-use`, `weak-password`, `user-disabled`, `too-many-requests`, `network-request-failed`).
6. **Cierre de sesión:** Invoca `FirebaseAuth.signOut()` y retorna a `WelcomeScreen` limpiando el historial de rutas.

## 3. Pantallas Afectadas
- `AuthGate` (`lib/screens/auth_gate.dart`): enrutamiento reactivo según estado persistido de sesión.
- `WelcomeScreen` (`lib/screens/welcome_screen.dart`): botones `[ Ingresar ]` -> `LoginScreen` y `[ Registrarse ]` -> `RegisterScreen()`.
- `LoginScreen` (`lib/screens/login_screen.dart`): formulario email/contraseña + manejo de errores.
- `RegisterScreen` (`lib/screens/register_screen.dart`): formulario exclusivo de registro de Apoderado.
- `ProfileScreen` (`lib/screens/profile_screen.dart`): visualización de datos del apoderado autenticado y cierre de sesión.

## 4. Criterios de Aceptación (Gherkin)

### CA-001.1 — Registro exitoso de apoderado
- **Dado que** un apoderado está en `WelcomeScreen` y presiona `[ Registrarse ]`,
- **Cuando** completa todos los campos obligatorios con un correo válido y contraseñas coincidentes (>= 6 caracteres),
- **Entonces** el sistema crea el usuario en Firebase Auth, guarda su documento en `users/{uid}` con `rol = "apoderado"` y navega a `ApoderadoDashboard`.

### CA-001.2 — Persistencia de sesión al reiniciar la app
- **Dado que** el apoderado inició sesión previamente y no ha cerrado sesión,
- **Cuando** vuelve a abrir la aplicación,
- **Entonces** `AuthGate` detecta la sesión activa de Firebase Auth, valida `users/{uid}` y abre `ApoderadoDashboard`.

### CA-001.3 — Inicio de sesión con credenciales inválidas
- **Dado que** el usuario está en `LoginScreen`,
- **Cuando** ingresa credenciales incorrectas (`user-not-found`, `wrong-password` o `invalid-credential`),
- **Entonces** muestra el mensaje `"Credenciales inválidas. Revisa tu correo y contraseña."` sin cerrar la aplicación.

### CA-001.4 — Cierre de sesión seguro
- **Dado que** el apoderado está autenticado en `ApoderadoDashboard`,
- **Cuando** presiona `[ Cerrar sesión ]`,
- **Entonces** se cierra la sesión en Firebase Auth y vuelve a `WelcomeScreen` sin poder regresar con el botón Atrás.
