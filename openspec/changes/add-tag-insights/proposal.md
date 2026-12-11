## Why

`add-day-tags` deja registrar etiquetas por día, pero hoy no se ve nada de ellas más allá de leerlas: la promesa que hace atractivas las etiquetas en Daylio, DailyBean y How We Feel (`aso/competitors/2026-11-29.md`) es descubrir patrones, es decir, qué días con cierta etiqueta se parecen en el ánimo. Este change cierra ese ciclo con una tarjeta en Insights y le da a Premium una razón concreta para existir además de Year in Pixels.

## What Changes

- Insights gana una tarjeta "Etiquetas y ánimo" entre el mood por día de la semana y Year in Pixels. Para cada una de las etiquetas más usadas de los últimos 90 días muestra cuántos días la tuvo y cómo se reparten por categoría esos días frente a los días sin ella, con el nombre de cada categoría siempre legible.
- Es **Premium**: quien no está suscrito ve la tarjeta difuminada con una ilustración fija (nunca sus etiquetas ni sus datos) y "Ver con Premium", que abre la hoja con `source` = `insights`.
- La tarjeta no dice que una etiqueta cause un ánimo ni presenta una categoría como mejor que otra: solo compara repartos ("días con" frente a "días sin").
- Con pocos datos (una etiqueta necesita al menos 4 días con ella y 4 sin ella en el rango, y la cuenta total al menos 14 entradas) la tarjeta muestra un estado de datos insuficientes que invita a etiquetar más días.
- Con el bloqueo de notas activo la tarjeta no muestra nombres de etiquetas: ofrece el marcador de bloqueo y desbloquear, igual que el resto de la app.
- Textos en inglés, español, alemán, francés e italiano.

Sin cambios incompatibles, sin datos nuevos en el dispositivo ni salidas nuevas: el cálculo es local.

## Capabilities

### New Capabilities
Ninguna.

### Modified Capabilities
- `insights-screen`: la tarjeta "Etiquetas y ánimo" (contenido, umbrales, accesibilidad y bloqueo de notas) y su lugar entre lo gratis y lo Premium.

## Impact

- **Dominio:** un servicio puro nuevo en `features/insights/domain/services/` (reparto por categoría con y sin etiqueta) y constantes nuevas en `InsightsThresholds`. Sale del nivel de la categoría y de la categoría misma, nunca de `intensity` (ADR 0003); un test lo vigila como en los otros servicios de Insights.
- **UI:** una tarjeta nueva y su ilustración de vista previa en `features/insights/presentation/`, cableadas en `InsightsScreen` junto al resto, con `LockedInsightCard` para quien no está suscrito y `NoteLockCubit` para ocultar nombres.
- **Localización:** getters nuevos en `AppStrings` y sus 5 subclases.
- **Sin dependencias nuevas, sin analíticas nuevas y sin cambios en App Privacy, Data safety ni la política:** no sale ningún dato del dispositivo. El único evento relacionado es el `store_opened` que ya existe con `source` = `insights`.
- **Depende de `add-day-tags`**: no se puede aplicar ni archivar antes de que esa versión esté publicada y su spec `day-tags` archivada.
