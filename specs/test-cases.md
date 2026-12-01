# Matriz de Casos de Prueba (Test Cases)

| ID | Módulo | Escenario de Prueba | Resultado Esperado | Estado |
|---|---|---|---|---|
| **TC-01** | Registro | Campos obligatorios vacíos en registro | Muestra mensaje *"Este campo es obligatorio"* | PASADO |
| **TC-02** | Registro | Registrar niño con edad fuera de rango (5 años) | Muestra error *"El niño debe tener entre 7 y 12 años"* | PASADO |
| **TC-03** | Registro | Contraseñas no coincidentes | Muestra mensaje *"Las contraseñas no coinciden"* | PASADO |
| **TC-04** | Base de Datos | Verificar guardado de niño en colección `children` | El documento se crea en Firestore dentro de `children` | PASADO |
| **TC-05** | Login | Iniciar sesión con datos correctos de Dentista | Redirige a `DentistaDashboard` | PASADO |
| **TC-06** | Perfil | Visualización de perfil con rol Niño | Muestra sólo campos de niño, ocultando RUT, Teléfono y Registro profesional | PASADO |
| **TC-07** | Sesión | Presionar botón `[ Cerrar sesión ]` | Cierra sesión en Firebase y regresa a `WelcomeScreen` | PASADO |