# Movimientos App (iOS)

App iOS de movimientos de cuenta — componente móvil de la prueba técnica
(iOS + .NET). Acceso por biometría, lista de movimientos paginada con scroll
infinito, agrupación por fecha, búsqueda, archivado local y filtros.

## Requisitos

- Xcode 26 o superior
- Simulador o dispositivo con **iOS 18.0+**
- El backend (`MovimientosApi`) corriendo en `http://localhost:5090`

## Cómo ejecutar

1. **Arranca primero el backend** (`MovimientosApi`, ver su README). Debe quedar
   escuchando en `http://localhost:5090`.
2. Abre `MovimientosApp.xcodeproj` en Xcode.
3. Elige un simulador de iPhone con iOS 18+ (ej. iPhone 16).
4. Ejecuta con **⌘R**.

### Biometría en el simulador

Al abrir, la app solicita autenticación biométrica. En el simulador:

- Activa la biometría: menú **Features → Face ID → Enrolled**.
- Para autenticar: **Features → Face ID → Matching Face** (o *Non-matching Face*
  para probar el fallo y el reintento).

En un dispositivo físico se usa el Face ID / Touch ID real.

### Ejecutar contra un dispositivo físico

`localhost` no resuelve desde un iPhone físico. Cambia `APIConfiguration.baseURL`
(en `Networking/APIConfiguration.swift`) por la IP de la Mac en la red local
(ej. `http://192.168.x.x:5090`).

### Pruebas

**⌘U** en Xcode, o por línea de comandos:

```bash
xcodebuild test -scheme MovimientosApp \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Arquitectura

**MVVM + Clean Architecture**, con capas separadas y un único sentido de
dependencia (la presentación depende de abstracciones del dominio):

| Carpeta | Responsabilidad |
|---|---|
| `Domain/` | Entidades y protocolos; sin dependencias de UI, red ni persistencia |
| `Networking/` | Cliente HTTP genérico (async/await), errores tipados, decodificación |
| `Data/` | DTOs, mapeo DTO→dominio y repositorio remoto |
| `Persistence/` | Core Data: stack, entidad y store de movimientos archivados |
| `Security/` | Servicio de biometría (`LocalAuthentication`) |
| `Presentation/` | Vistas y ViewModels (`@Observable`), una carpeta por pantalla |
| `Presentation/Components/` | Componentes de UI reutilizables |

Los ViewModels dependen de **protocolos** (`MovementRepositoryProtocol`,
`ArchivedMovementStoring`, `BiometricAuthenticating`), lo que permite inyectar
dobles de prueba — ver `MovimientosAppTests`.

## Decisiones técnicas

- **SwiftUI**; concurrencia con **async/await**; observación con el framework
  **Observation** (`@Observable`).
- Deployment target **iOS 18.0** (Xcode 26 propone 26.5 por defecto, que
  excluiría casi todos los dispositivos; se bajó a un mínimo razonable).
- **Sin dependencias externas**: solo frameworks de Apple.
- **Core Data con modelo definido por código** (sin archivo `.xcdatamodeld`):
  para una sola entidad mantiene toda la definición en Swift, versionable.
- **ATS**: `NSAllowsLocalNetworking` en `Info.plist` para permitir HTTP a
  `localhost` en desarrollo.

## Cómo funciona la biometría

`Security/BiometricAuthService` usa `LocalAuthentication`. Al abrir la app,
`RootView` muestra `AuthenticationView`, que lanza la evaluación biométrica
automáticamente y bloquea el módulo de movimientos hasta que sea exitosa. Se
manejan los casos de: dispositivo sin biometría configurada, error, cancelación
y reintento.

## Cómo funciona la paginación

`MovementsViewModel` carga la primera página (últimos 30 días) y, cuando el
scroll se acerca al final de la lista (umbral de 5 items), solicita la siguiente.
La metadata `hasMore` del API indica si quedan más páginas. El *pull to refresh*
recarga desde la página 1 sin ocultar la lista.

## Cómo funciona la persistencia local de archivados

Al archivar un movimiento (swipe), se guarda en **Core Data** el **snapshot
completo** del movimiento (decisión D3), no solo su id. Así el tab "Archivados"
se renderiza directamente desde Core Data, sin depender de qué páginas del API
estén cargadas en memoria. Al desarchivar, el registro se elimina. Filtros:

- **Todos**: la lista del API.
- **Archivados**: los snapshots de Core Data.
- **Desarchivados**: la lista del API menos los archivados.

## Agrupación por fecha

La calcula el **backend** (regla D1): cada movimiento llega con `groupKey` y
`groupLabel`. El cliente solo dibuja un encabezado de sección cuando el
`groupKey` cambia entre dos items consecutivos; las secciones vacías no se
muestran.

## Evidencia visual

![Pantalla de movimientos](docs/captura-movimientos.png)

Flujo recomendado para el video corto: apertura → biometría → carga de
movimientos → scroll infinito → archivado por swipe → filtro de archivados →
desarchivado → pull to refresh.

## Escalabilidad: de 1.500 a 50.000 movimientos

La app ya está preparada para volúmenes grandes:

- **Paginación + scroll infinito**: nunca se cargan los 50.000 de golpe; se
  traen bloques de 20 bajo demanda.
- **`List` perezosa**: SwiftUI solo renderiza y mantiene las celdas visibles.
- **Búsqueda y filtros server-side**: el trabajo pesado lo hace el backend.

Siguientes pasos para 50.000+:

- Liberar de memoria las páginas lejanas del viewport (ventana deslizante).
- Paginación por cursor/keyset en lugar de offset (en conjunto con el backend).
- Caché local de la primera página para un arranque instantáneo.

## Estado

App completa: tareas `FE-01` a `FE-17` del backlog implementadas y probadas.
