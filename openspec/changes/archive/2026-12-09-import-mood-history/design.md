## Context

Ver `proposal.md`. Restricciones del código actual:

- `MoodEntry.mood` guarda la **ruta del asset**; el archivo usa el id estable. `intensity` no está en el archivo (ADR 0001).
- `MoodDefinitionResolver.byAssetPath` y `byId` caen en *happy* ante un valor desconocido: no sirven para validar.
- `MoodRepositoryImpl.saveMood` recorre toda la caja en cada llamada (migración heredada) y aplica su propia regla para conservar `loggedAt`.
- `MoodCubit.save` dispara estados, analíticas y, desde el Log, el pedido de calificación. `WatchSyncHost` ya refresca tras cambios externos con `MoodCubit.fetchAll` y `CalendarCubit.refresh`.
- El coordinador del reloj publica al arrancar, al reanudar, tras procesar su buzón y al cambiar compras o idioma; escribir en Hive no publica nada por sí solo.
- El CI usa Flutter 3.32.1 (Dart 3.8) y el equipo local 3.44: `pub get` local puede resolver versiones que el CI no compila (ya pasa con `local_auth`).

## Goals / Non-Goals

**Goals:**
- Reglas de combinación en código puro, probables sin plugins ni Hive.
- Que un fallo o un archivo malo nunca dañe ni filtre las entradas existentes.

**Non-Goals:**
- Una abstracción para varios formatos de importación: solo existe el nuestro.
- Revisar cuándo publica el reloj al guardar desde el Log (posible hueco previo, ver Open Questions).
- Cambiar el esquema de Hive.

## Decisions

### 1. Tres piezas separadas: leer, planificar, aplicar
- **Lector** (`data/services`): bytes → entradas válidas + cuenta de omitidas, o un error tipado (`invalidFile`, `newerVersion`).
- **Planificador** (`domain/services`, puro): entradas del archivo + entradas locales → qué añadir, qué completar y cuántas se conservan.
- **Caso de uso** (`domain/usecases`): `preview` (leer y planificar) y `apply`.

`apply` vuelve a leer las entradas locales y recalcula el plan antes de escribir; el resultado que se muestra es el de ese segundo plan. El reloj puede escribir mientras el resumen está abierto. Alternativa descartada: guardar el plan del resumen y escribirlo tal cual (podría pisar esa elección).

### 2. Escritura por lote nueva en `MoodRepository`
Un método que recibe las entradas ya resueltas: corre la migración una vez y hace un solo `putAll` con las claves diarias, sin la regla de `loggedAt` de `saveMood` (el planificador ya decidió el valor). Alternativa descartada: llamar a `saveMood` por entrada; con 1.500 entradas son unos 2 millones de elementos recorridos.

`putAll` no es una transacción con reversión. Se acepta: la importación solo añade o completa, así que un corte a medias no destruye nada y repetirla termina el trabajo.

Al completar una nota se parte de la **entrada local** y solo cambia `note`.

### 3. Validación estricta de ids y fechas
El mood se busca en `allMoodDefinitions` por id exacto; si no está, se omite. De la definición salen `assetPath` e `intensity`. La fecha se valida reconstruyéndola (rechaza `2026-02-30`) y comparándola con hoy mediante un reloj inyectable. No se usa `entryCount` ni `generatedAt` para validar: manda la lista `entries`.

### 4. `loggedAt` como hora local sin zona
Se escribe con `toIso8601String()` sobre la hora local y se lee tal cual, así la hora y el día calendario no cambian al importar en otra zona horaria, que es lo que usa el detalle del día. Alternativa descartada: UTC; movería entradas nocturnas a otro día y dejaría de mostrarse su hora. Un valor con zona (archivo editado a mano) se convierte a local.

### 5. Errores sin contenido del archivo
El `FormatException` de `jsonDecode` incluye un fragmento del texto fuente. El lector lo captura y devuelve el error tipado **sin** conservar la excepción, su mensaje ni su traza; un archivo inválido es un resultado esperado y no se manda a `recordError`. Solo los fallos de escritura se registran con `recordError`, sin contexto de entradas.

### 6. Sin eventos de analíticas
La importación puede registrarse en el log local, pero no se añade a `analyticsAllowlist`, igual que la exportación. Así no cambian `usage-analytics` ni las declaraciones de las tiendas.

### 7. Selector de archivos: `file_picker` 11.0.3

Se empezó con `file_selector` 1.0.4 y se descartó al probarlo: **en iOS no abría el selector**. `file_selector_ios` 0.5.3+2 lo presenta desde `UIApplication.delegate.window`, que está vacío porque la app usa el ciclo de vida de escenas (`UIApplicationSceneManifest`). El soporte llegó en la 0.5.3+5, que exige Flutter 3.38 y el CI usa 3.32.1. Los tests no podían verlo: el selector va inyectado. `file_picker` busca la ventana principal en `UIApplication.windows` y funciona. Su versión se fija porque las 12 y posteriores piden un Flutter más nuevo.

- No pide permisos: su manifiesto de Android no declara ninguno.
- En iOS, el `Podfile` pone `Pod::PICKER_MEDIA` y `Pod::PICKER_AUDIO` en `false`: solo queda el selector de documentos, sin `DKImagePickerController` ni APIs de fotos o de audio. Depende de CocoaPods; si algún día se activa Swift Package Manager, su `Package.swift` enciende los tres y hay que revisarlo.
- iOS filtra por la extensión `json`. Android no filtra: los proveedores de archivos pueden dar a un `.json` otro tipo MIME y un filtro lo dejaría deshabilitado. La validación del contenido es la que protege.
- El plugin entrega una **copia** del archivo, que contiene notas: se borra tras leerla, y solo si está dentro de los directorios temporales de la app (nunca el original).
- El tamaño se comprueba antes de leer el contenido en Dart.

La pantalla recibe el selector inyectado, como `shareFile` y `openUrl`.

### 8. Flujo en la interfaz
Fila nueva con su propio estado, como `_ExportHistoryRow`. El resumen es un diálogo de confirmación. Tras aplicar con cambios: `MoodCubit.fetchAll()`, `CalendarCubit.refresh()` y una publicación al reloj (`WatchSyncCoordinator.schedulePublish`, inocua en Android con el canal nulo). No se usa `MoodCubit.save`, así que no hay pedido de calificación, analíticas ni cambio de pestaña. El `LogScreen` ya adopta una entrada que llega de fuera cuando no está editando.

## Risks / Trade-offs

- [El Log está editando hoy una entrada sin nota y la importación completa esa nota; guardar después la pisa] → Se acepta: es la misma situación que con el reloj y la acción explícita de guardar gana. El resto de fechas no se ve afectado.
- [Tras importar, el siguiente guardado puede lanzar el pedido de calificación en un teléfono recién configurado] → Se acepta: es alguien que ya usaba la app.
- [Un archivo editado a mano permite crear entradas con moods premium] → Se acepta: solo es historial en el dispositivo y no desbloquea nada.
- [Un mood añadido en una versión futura se omite en una versión anterior con el mismo `formatVersion`] → Se cuenta como omitida. Si se añaden moods, decidir si sube `formatVersion`.
- [Solo ayuda a quien exportó antes] → No presentarlo como respaldo automático en la app ni en el sitio.
- [El export pasa a incluir la hora de registro] → La política de privacidad lo dice.

## Migration Plan

Sin migración de datos. Los archivos v1 ya exportados siguen sirviendo. Revertir es quitar la fila; las entradas importadas son entradas normales.

El sitio se despliega al mergear `site/`: su cambio va en un PR aparte que se mergea cuando la versión con importación esté publicada, para que no describa algo que aún no existe.

## Open Questions

- Al guardar desde el Log no se encontró una publicación inmediata al reloj, aunque `watch-mood-picker` y el comentario del coordinador dicen que se publica cuando cambia el mood de hoy. No se probó en dispositivos. Revisarlo aparte; no cambia este diseño.
