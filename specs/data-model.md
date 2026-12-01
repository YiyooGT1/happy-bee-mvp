# Modelo de Datos — Cloud Firestore

## 1. Colección `users`
Almacena la cuenta principal y credenciales asociadas al `UID` de Firebase Auth.

| Campo | Tipo | Descripción |
|---|---|---|
| `nombre` | String | Nombre del usuario |
| `apellido` | String | Apellido del usuario |
| `email` | String | Correo electrónico de acceso |
| `rol` | String | Rol asignado (`apoderado`, `nino`, `dentista`) |
| `rut` | String (Opcional) | Identificación (Apoderado / Dentista) |
| `telefono` | String (Opcional) | Contacto telefónico (Apoderado / Dentista) |
| `especialidad` | String (Opcional) | Especialidad médica (Dentista) |
| `numeroRegistroProfesional` | String (Opcional) | Registro de salud (Dentista) |
| `fechaRegistro` | String | Fecha en formato ISO8601 |

## 2. Colección `children`
Almacena el registro independiente de los niños asociados a un apoderado.

| Campo | Tipo | Descripción |
|---|---|---|
| `nombre` | String | Nombre del niño/a |
| `apellido` | String | Apellido del niño/a |
| `fechaNacimiento` | String | Fecha de nacimiento (YYYY-MM-DD) |
| `edad` | Number | Edad en años (7 a 12) |
| `sexo` | String | Sexo (`Masculino` / `Femenino`) |
| `apoderadoEmail` | String | Correo del apoderado vinculado |