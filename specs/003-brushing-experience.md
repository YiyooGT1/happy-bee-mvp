# Spec 003 — Experiencia Guiada de Cepillado (~2 min con Barrido y Zonas)

- **Estado:** Implementada (MVP CP-430-0)
- **Requerimientos relacionados:** `RF-03` (`RF-06`, `RF-07`), `RNF-02`, `RNF-03`
- **Dependencias:** `specs/002-child-profile.md`, `specs/004-camera-evidence.md`

---

## 1. Objetivo
Guiar al niño/a (7–12 años), bajo supervisión de su apoderado, durante una sesión interactiva de cepillado dental con duración por defecto de **120 segundos** (configurable en modo demo/prueba para defensa), basada en técnica de **barrido** y cobertura secuencial de **4 zonas bucales**.

## 2. Diseño Funcional de la Sesión
1. **Precondición:** Debe existir un perfil infantil seleccionado (`childId`) bajo la sesión del apoderado (`apoderadoUid`).
2. **Identificador único de sesión (`sessionId`):**
   - Al iniciar la sesión (`[ Comenzar cepillado ]`), la app reserva un único `sessionId` (`BrushingSessionService.reserveSessionId()`).
   - Todo el ciclo de vida de la sesión (evidencia de cámara y guardado final) referencia ese mismo `sessionId`, impidiendo duplicados mediante `SetOptions(merge: true)`.
3. **Duración configurable y 4 zonas bucales:**
   - Duración por defecto: **120 segundos** (4 zonas × 30 s).
   - Selector previo (estado `ready`): `120 s (Estándar)`, `40 s (Demo)` y `20 s (Demo rápido)` para facilitar pruebas y defensa CP-430-0.
   - Zonas secuenciales (cada una ocupa `targetDurationSeconds / 4`):
     1. **Zona 1 — Superior Derecha:** Barrido suave de arriba hacia abajo (desde la encía hacia el diente), caras externas, internas y muelas.
     2. **Zona 2 — Superior Izquierda:** Barrido vertical de arriba hacia abajo cubriendo toda la arcada superior izquierda.
     3. **Zona 3 — Inferior Izquierda:** Barrido suave de abajo hacia arriba (desde la encía hacia el diente).
     4. **Zona 4 — Inferior Derecha:** Completa el barrido inferior derecho y las superficies masticatorias.
4. **Elementos de interfaz:**
   - Perfil infantil activo (`ChildAvatarWidget` + nombre y edad).
   - Temporizador regresivo total (`MM:SS`) y tiempo de zona restante.
   - Diagrama visual de 4 cuadrantes resaltando la zona activa + animación del movimiento de **barrido**.
   - Controles: `Pausar` / `Reanudar`, `Finalizar sesión` (guarda con duración/zonas alcanzadas y estado `ended_early`) y salida con confirmación (`Cancelar` descarta sin guardar).
5. **Estados de la sesión:**
   - `ready`: resumen previo + selector de duración + aviso transparente de cámara para evidencia.
   - `active`: temporizador corriendo; habilita la ventana de captura aleatoria (`specs/004-camera-evidence.md`).
   - `paused`: temporizador detenido temporalmente; no dispara captura automática mientras esté en pausa.
   - `saving` / `completed`: al llegar a `0` o finalizar manualmente, espera la subida en curso (si la hubo) y guarda **una única vez** en `brushing_sessions/{sessionId}`.
