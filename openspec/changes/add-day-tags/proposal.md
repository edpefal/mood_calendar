## Why

Quien registra su ánimo todos los días quiere saber qué lo influye: el análisis de competidores (`aso/competitors/2026-11-29.md`) muestra que las actividades o etiquetas por día son lo más pedido (20 menciones en 3 apps, ligadas a descubrir patrones) y Mood Calendar no tiene ninguna forma de registrar contexto. Este es el bloque 1: registrar y ver etiquetas. El cruce con el ánimo en Insights es un change aparte (`add-tag-insights`).

## What Changes

- Una Mood Entry puede llevar etiquetas (texto): hasta 2 por día y 10 nombres distintos en total en la cuenta gratis, y hasta 5 por día y 30 con Premium; nombre de hasta 20 caracteres. El vocabulario son los nombres en uso, sin catálogo aparte.
- El Log gana una píldora "Etiquetas" junto a la de la nota y una hoja para elegir, crear, renombrar y borrar etiquetas, con 10 sugerencias en el idioma del dispositivo. Las etiquetas viajan con el borrador y se guardan con Guardar.
- La tarjeta Saved y el detalle del día muestran las etiquetas como chips de solo lectura. El calendario no cambia.
- Al tocar el tope se abre la hoja de suscripción (`source` = `tags`) con una cápsula de contexto; nada existente se recorta ni se pierde si alguien deja de pagar.
- El bloqueo de notas oculta las etiquetas (marcador único, desbloqueo para abrir la hoja) y un test vigila que ninguna pantalla las muestre por otro camino.
- El reloj conserva las etiquetas del día al elegir un mood; no las muestra ni las edita.
- El historial exportado pasa a `formatVersion` 3 con `tags` por entrada; la importación lee v1, v2 y v3, normaliza los nombres y completa las etiquetas de un día sin etiquetas cuando el mood coincide.
- Analíticas: `source` = `tags` en abrir la hoja y el parámetro `has_tags` al guardar; ningún nombre de etiqueta sale del dispositivo.
- Textos en inglés, español, alemán, francés e italiano.

No hay cambios incompatibles: el campo nuevo es opcional y las entradas anteriores quedan sin etiquetas.

## Capabilities

### New Capabilities
- `day-tags`: etiquetas por entrada: vocabulario, normalización, topes, hoja de etiquetas, sugerencias, renombrar y borrar, conservación al reescribir una entrada y visualización de solo lectura.

### Modified Capabilities
- `home-mood-log`: la píldora de etiquetas junto a la de nota y las etiquetas en el estado Saved.
- `note-lock`: el bloqueo oculta las etiquetas y pide desbloquear para abrir la hoja.
- `watch-mood-picker`: el reloj conserva las etiquetas del día.
- `mood-history-export`: formato v3 con `tags`.
- `mood-history-import`: acepta v3, normaliza las etiquetas y las completa sin reemplazar las del teléfono.
- `usage-analytics`: `source` = `tags`, parámetro `has_tags` y `tags` entre las claves bloqueadas.
- `premium-subscription`: el tope de etiquetas es una de las formas de abrir la hoja a petición del usuario.

## Impact

- **Dominio y datos:** `MoodEntry`, `MoodModel` (`HiveField(5)`, regenerar con `build_runner`), `MoodRepositoryImpl.saveMood`/`saveMoods` y servicios puros nuevos (normalización, vocabulario y política de topes).
- **Escrituras de entradas que no deben perder etiquetas:** `MoodCubit`, `ProcessWatchInboxUseCase`, el primer registro del onboarding y la importación.
- **UI:** `LogScreen`, la hoja de etiquetas (nueva), `DayDetailSheet`, un `TagChips` hermano de `NoteText`, `NoteLockCubit` y la cápsula de `showPremiumSheet`.
- **Exportar e importar:** `JsonMoodHistoryExporter`, el lector y el planificador de importación y el resumen.
- **Telemetría:** allowlist de `AppTelemetryEvents`, `blockedContextKeys` y `PremiumSource`.
- **Localización:** `AppStrings` y sus 5 subclases, con un getter de plural.
- **Sin dependencias nuevas y sin cambios en las declaraciones de privacidad** (App Privacy, Data safety y política): no sale ningún dato nuevo del dispositivo.
