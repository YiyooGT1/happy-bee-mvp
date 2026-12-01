# Protocolo de Autenticación y Seguridad

## Proveedor de Autenticación
* **Firebase Authentication:** Servicio de gestión de usuarios mediante el proveedor `EmailAuthProvider`.

## Flujo de Login y Persistencia
1. El usuario envía sus credenciales mediante `FirebaseAuth.signInWithEmailAndPassword()`.
2. Al autenticarse, se obtiene el `uid` único del usuario en sesión.
3. Se realiza una lectura a la colección `users` en Firestore filtrando por dicho `uid`.
4. La aplicación mapea la respuesta al modelo `UserModel` y determina la vista a desplegar evaluando la propiedad `rol`.
5. El cierre de sesión invoca `FirebaseAuth.signOut()`, destruyendo el estado de sesión local y redirigiendo a la pantalla de bienvenida.