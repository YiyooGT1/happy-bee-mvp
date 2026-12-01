# Arquitectura del Sistema — HappyBee MVP (CP-430-0)

## 1. Visión General
HappyBee MVP está construido como una aplicación móvil **Android** en **Flutter** conectada directamente a servicios serverless de **Firebase** (**Authentication**, **Cloud Firestore** y **Firebase Storage**), siguiendo una arquitectura en capas liviana y mantenible.

```mermaid
flowchart TD
    UI["UI / Screens (Welcome, Login, Register, ApoderadoDashboard, Brushing, History)"]
    Theme["Theme & Brand (HappyBeeTheme, HappyBeeColors)"]
    Models["Models (UserModel, ChildProfileModel, BrushingSessionModel)"]
    Services["Services (AuthService, ChildService, BrushingService, CameraEvidenceService, StorageService)"]
    FBAuth["Firebase Authentication (Email/Password)"]
    FBFs["Cloud Firestore (users, children, brushing_sessions)"]
    FBSt["Firebase Storage (evidences/{apoderadoUid}/{childId}/{sessionId}.jpg)"]

    UI --> Theme
    UI --> Models
    UI --> Services
    Services --> Models
    Services --> FBAuth
    Services --> FBFs
    Services --> FBSt
```

---

## 2. Organización de Capas en `lib/`

| Carpeta / Archivo | Responsabilidad |
|---|---|
| `lib/main.dart` | Punto de entrada, inicialización de Firebase (`DefaultFirebaseOptions`) y configuración global de `MaterialApp` con `HappyBeeTheme`. |
| `lib/firebase_options.dart` | Credenciales generadas por FlutterFire CLI para el proyecto Firebase activo (debe regenerarse al vincular el nuevo proyecto). |
| `lib/theme/app_theme.dart` | Paleta corporativa, colores del logo, constantes tipográficas (`Louis George Cafe Bold`, `Heatwood`) y `ThemeData` Material 3. |
| `lib/models/` | Modelos de dominio inmutables/serializables: `UserModel`, `ChildProfileModel`, `BrushingSessionModel`. |
| `lib/services/` | Comunicación encapsulada con Firebase Auth, Firestore y Storage (`AuthService`, `StorageService`, y futuros servicios de dominio). |
| `lib/screens/` | Pantallas del flujo MVP exclusivamente para Apoderado: bienvenida, autenticación, perfil, panel del apoderado, y en fases siguientes sesión guiada e historial. |

---

## 3. Flujo de Navegación MVP (Solo Apoderado)

```mermaid
flowchart LR
    W["WelcomeScreen"] -->|Ingresar| L["LoginScreen"]
    W -->|Registrarse| R["RegisterScreen (Apoderado)"]
    R -->|Cuenta creada| L
    L -->|Auth OK + Rol Apoderado| D["ApoderadoDashboard"]
    D -->|Mi Perfil| P["ProfileScreen"]
    D -->|Cerrar sesión| W
    D -->|Iniciar cepillado| B["BrushingSessionScreen (Fase 3-4)"]
    D -->|Ver historial| H["BrushingHistoryScreen (Fase 5)"]
```

---

## 4. Decisiones Técnicas Clave
1. **Propiedad por `uid` en lugar de `email`:** Aunque la base previa usaba `apoderadoEmail` en `children`, el MVP introduce `apoderadoUid` como llave obligatoria de propiedad para habilitar reglas estrictas `request.auth.uid == resource.data.apoderadoUid` en Firestore y Storage.
2. **Idempotencia en sesiones de cepillado:** El `sessionId` se reserva en memoria al comenzar la sesión. Al finalizar (o ante fallo/denegación de cámara), la escritura usa `doc(sessionId).set(..., SetOptions(merge: true))` con guarda booleana local para garantizar cero duplicados.
3. **Aislamiento de módulos fuera de alcance:** Los archivos heredados de Entrega 1 (`role_selection_screen.dart`, `nino_dashboard.dart`, `dentista_dashboard.dart`) no se eliminan sin aprobación, pero quedan excluidos de la navegación del MVP.
