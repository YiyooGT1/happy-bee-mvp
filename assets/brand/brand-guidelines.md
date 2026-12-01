# Guía de Marca y Lineamientos Visuales — HappyBee 🐝

Este documento define los colores oficiales, tipografías y criterios de uso visual para la aplicación **HappyBee MVP**. Toda la configuración programática centralizada vive en `lib/theme/app_theme.dart`.

---

## 1. Paleta Corporativa

| Token | Hex | Muestra Visual / Rol en la UI |
|---|---|---|
| **Bee Yellow (Primario Acento)** | `#FEEF2F` | Botones CTA primarios, destacados lúdicos, resaltes de progreso |
| **Happy Blue (Primario Marca)** | `#2773BA` | AppBar, botones principales de acción, títulos clave, enlaces |
| **Medium Sky Blue** | `#72A4D2` | Íconos activos, bordes de enfoque, acciones secundarias |
| **Soft Sky Blue** | `#98BBDE` | Chips seleccionados, indicadores de zona activa, bordes suaves |
| **Pastel Blue** | `#CFE3F6` | Tarjetas de resumen, contenedores de instrucciones de barrido |
| **Light Ice Blue** | `#E1EEF9` | Fondos de inputs (`TextFormField`), tarjetas elevadas suaves |
| **App Background Blue** | `#EEF5FC` | Fondo general de pantallas (`Scaffold.backgroundColor`) |
| **Warm Honey Cream** | `#FDFAD7` | Tarjetas de bienvenida, mensajes positivos al finalizar cepillado |

---

## 2. Paleta Oficial del Logo

| Token | Hex | Uso |
|---|---|---|
| **Logo Yellow** | `#FCDA00` | Cuerpo principal de la abeja HappyBee |
| **Logo Charcoal** | `#231F20` | Contornos del logotipo y texto de alto contraste sobre amarillo/crema |
| **Wing Light Cyan** | `#BAE4EF` | Color base de las alas del logotipo |
| **Wing Slate Blue** | `#6F9FAF` | Sombra y detalle de alas |
| **Wing Highlight** | `#EBF4F7` | Brillo superior y reflejos |

---

## 3. Tipografía Oficial

| Familia | Uso Recomendado | Peso / Estilo |
|---|---|---|
| **`Louis George Cafe Bold`** | Títulos de pantallas, encabezados de tarjetas, botones principales, temporizador (`02:00`) y etiquetas de zonas | Bold (`FontWeight.w700`) |
| **`Heatwood`** | Marca display (`HappyBee`), mensajes motivacionales para niños (7–12 años) y acentos lúdicos | Regular / Display |

> **Nota técnica:** Hasta incorporar los archivos `.ttf`/`.otf` en `assets/fonts/` y declararlos en `pubspec.yaml`, `HappyBeeTheme` define estas familias con fallback limpio del sistema Android para no romper renderizado ni análisis estático.

---

## 4. Criterios de Contraste y Usabilidad (7–12 años)
- Sobre **#FEEF2F** (Amarillo) o **#FDFAD7** (Crema), usar texto e íconos en **#231F20** (Carbón) para asegurar legibilidad.
- Sobre **#2773BA** (Azul HappyBee), usar texto e íconos en **#FFFFFF** o **#EEF5FC**.
- Mantener áreas táctiles amplias (altura mínima de botones `>= 50 dp`) y bordes redondeados amigables (`16 dp`–`24 dp`).
