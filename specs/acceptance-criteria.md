# Criterios de Aceptación

## CA-01: Validaciones de Registro
* **Dado que** el usuario ingresa al formulario de registro,
* **Cuando** deja campos obligatorios vacíos o ingresa un correo sin formato válido,
* **Entonces** el sistema debe mostrar un mensaje descriptivo de error indicando el fallo.

## CA-02: Restricción de Edad para Niños
* **Dado que** se ingresa la fecha de nacimiento de un niño,
* **Cuando** la edad calculada sea menor a 7 años o mayor a 12 años,
* **Entonces** el sistema debe bloquear el registro y mostrar el mensaje: *"El niño debe tener entre 7 y 12 años de edad."*

## CA-03: Redirección por Rol
* **Dado que** el usuario inicia sesión correctamente,
* **Cuando** el sistema consulta la colección `users`,
* **Entonces** debe cargarse el dashboard correspondiente al campo `rol` guardado (`apoderado`, `nino` o `dentista`).