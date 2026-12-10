## Why

La app exporta el historial a JSON pero no puede volver a leerlo, así que esa copia no sirve para recuperar nada: quien no tiene respaldo del sistema, o pasa de iPhone a Android (o al revés), pierde sus entradas. El análisis de competidores del 2026-11-29 (`aso/competitors/2026-11-29.md`) pone "respaldo y restauración fiables" como el tema presente en las 4 apps revisadas (21 menciones).

## What Changes

- Nueva fila "Importar historial" en Settings > Privacy and data: elegir un archivo exportado por Mood Calendar, validarlo, ver un resumen y confirmar.
- La importación solo suma: si una fecha ya tiene entrada, **gana el teléfono**. La única excepción es completar la nota cuando la entrada local no tiene nota y el archivo trae una para el mismo mood.
- La importación es gratis y no pide autenticación, también con el bloqueo de notas activo. Las entradas con moods premium se importan aunque no haya suscripción.
- El archivo exportado pasa a `formatVersion: 2` y añade a cada entrada la hora de registro (`loggedAt`, nula si no se conoce). La importación acepta las versiones 1 y 2 y rechaza las más nuevas.
- Textos en en, es, de, fr e it.
- Política de privacidad y soporte del sitio (en y es) actualizados para explicar la importación y que el export incluye la hora de registro.

Fuera de alcance: importar datos de otras apps, "Abrir con Mood Calendar" desde otra app, un acceso desde el onboarding, respaldo automático, respaldo en una nube propia, exportar CSV o PDF e importar ajustes.

Límite conocido: importar solo ayuda a quien exportó antes; no recupera datos de quien nunca generó un archivo.

## Capabilities

### New Capabilities
- `mood-history-import`: importar desde Settings un archivo de historial exportado por la app: selección, validación, resumen y confirmación, reglas de combinación con lo que ya hay, refresco de la app y privacidad.

### Modified Capabilities
- `mood-history-export`: el archivo pasa a `formatVersion: 2` e incluye la hora de registro de cada entrada.
- `entry-log-time`: la hora de registro puede incluirse en el archivo que el usuario exporta (sigue fuera de analíticas y fallos).
- `settings-screen`: la sección Privacy and data incluye la fila "Importar historial".

## Impact

- Código: `features/mood/` (importador, reglas de combinación, escritura por lote en `MoodRepository`, exportador), `features/settings/presentation/` (fila y flujo), `core/localization/` (5 idiomas), `lib/main.dart` (cableado, refresco y publicación al reloj), fakes de `MoodRepository` en `test/`.
- Dependencias: un plugin para elegir archivos, con versiones compatibles con el Flutter del CI (3.32.1). No añade permisos.
- Privacidad: todo ocurre en el dispositivo; no hay datos recogidos nuevos, así que App Privacy y Data safety no cambian. Sin eventos nuevos de analíticas.
- Sitio y docs: `site/privacy/`, `site/support/` y sus versiones `es/`, `docs/risks.md` (dice que la app no importa su JSON), `CLAUDE.md` y `backlog.md`.
