# Especificaciones Técnicas — HappyBee

## Arquitectura de Pantallas (Flujo Mínimo)

1. **Pantalla 1 — Bienvenida:** Opciones de inicio: `[ Ingresar ]` y `[ Registrarse ]`.
2. **Pantalla 2 — Login:** Formulario de autenticación mediante correo y contraseña.
3. **Pantalla 3 — Selección de Rol:** Elección del tipo de cuenta (`Apoderado`, `Niño / Alumno`, `Dentista`).
4. **Pantalla 4 — Registro:** Formulario con validaciones dinámicas según rol.
5. **Pantalla 5 — Home Apoderado:** Dashboard principal de apoderados con acceso a perfil y botones de módulo.
6. **Pantalla 6 — Home Niño:** Dashboard interactivo con mensaje personalizado para niños.
7. **Pantalla 7 — Home Dentista:** Dashboard profesional para la gestión médica.
8. **Pantalla 8 — Perfil:** Visualización filtrada de los datos del usuario en sesión.
9. **Pantalla 9 — Cierre de Sesión:** Destrucción del token de sesión y retorno a la Bienvenida.