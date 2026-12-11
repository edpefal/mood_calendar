## Context

Insights calcula todo en el dispositivo con servicios puros de `features/insights/domain/services/` (`TrendCalculator`, `WeekdayProfile`, `YearPixels`) que sacan el valor de la categoría del Mood (ADR 0003) y nunca de `intensity`; un test falla si lo leen. Las tarjetas son de solo lectura, las Premium se bloquean con `LockedInsightCard` (ilustración fija, nunca datos del usuario) y los umbrales de datos viven en `InsightsThresholds`. Con `add-day-tags` cada `MoodEntry` lleva `tags` (nombres normalizados), el bloqueo de notas las oculta por un único camino (`TagChips`) y un test falla si otro archivo de presentación lee `.tags`.

Este change es el bloque 2 de las etiquetas: usar lo que `add-day-tags` ya guarda para mostrar patrones. Depende de ese change publicado.

## Goals / Non-Goals

**Goals:**
- Una tarjeta Premium que compare, por etiqueta, el reparto por categoría de los días con ella frente a los días sin ella.
- No sugerir causalidad ni jerarquía entre categorías, y no mostrar una cifra con datos que no la sostienen.
- Respetar el bloqueo de notas y el principio de que nada de las entradas sale del dispositivo.

**Non-Goals:**
- Filtrar o buscar entradas por etiqueta, ni abrir el detalle de los días de una etiqueta desde la tarjeta.
- Correlaciones entre etiquetas, estadística inferencial (valores p, intervalos), recomendaciones o textos del tipo "te hace sentir mejor".
- Rangos elegibles, ordenar o mostrar más de 5 etiquetas, o exportar el resultado.
- Eventos de analíticas nuevos.

## Decisions

**D1. Comparar repartos por categoría, no promedios.** Para cada etiqueta se calcula el porcentaje de días con ella en cada una de las cuatro categorías y el mismo reparto para los días sin ella. Un promedio del nivel (alto, medio, bajo) escondería los extremos y pondría una categoría "por encima" de otra, que es lo que ADR 0003 y la spec de Insights evitan; el reparto conserva el nombre de cada categoría. Alternativa descartada: una sola cifra "con Ejercicio, +0.4 de ánimo".

**D2. Rango fijo de 90 días que terminan hoy.** Es lo bastante largo para que una etiqueta tenga días, y lo bastante reciente para no mezclar épocas distintas. No hay selector: añadiría una segunda decisión a una tarjeta que ya compara dos cosas. Las constantes viven en `InsightsThresholds` para poder ajustarlas tras probar con datos reales.

**D3. Umbrales para no inventar.** Una etiqueta se muestra con al menos 4 días con ella y 4 sin ella; la tarjeta necesita al menos 14 entradas en el rango. Sin ellos un 100 % de dos días parece un hallazgo. Una etiqueta presente casi todos los días no tiene con qué compararse y se omite en vez de mostrar un "sin" vacío. Se muestran hasta 5 etiquetas, por días con ella y alfabético en empate, para que la tarjeta no crezca sin tope.

**D4. Lenguaje de "días con" y "días sin".** Los textos describen lo que hay ("Ejercicio · 6 días") y nunca dicen "te hace sentir". La leyenda lleva el nombre de las cuatro categorías, igual que las demás tarjetas, y las barras no usan flechas ni color de aprobación.

**D5. Barras apiladas dibujadas con widgets, sin `fl_chart`.** Son dos barras de cuatro segmentos con porcentaje: no necesitan ejes ni interacción. Evita otra gráfica sin árbol de accesibilidad: la tarjeta lleva `Semantics` por etiqueta con los porcentajes y los nombres.

**D6. Servicio puro nuevo y nombres por un solo camino.** `TagMoodBreakdown.compute(entries, today)` en `features/insights/domain/services/` devuelve, por etiqueta, los días y los dos repartos; lee `entry.tags` en dominio. La tarjeta recibe el resultado y pinta los nombres solo si `NoteLockCubit.conceals` es falso; en otro caso pinta el marcador "Etiquetas bloqueadas" de `add-day-tags` y la acción de desbloquear. La descripción accesible tampoco nombra etiquetas mientras estén ocultas. Un test falla si otro archivo de presentación de Insights lee `.tags`.

**D7. Lo gratis ve una ilustración, no su dato.** `LockedInsightCard` con una vista previa fija de barras sin texto de etiquetas, como las demás tarjetas Premium. "Ver con Premium" abre la hoja con `source` = `insights`, que ya existe, así que no hay eventos nuevos. La suscripción que vence conserva etiquetas y entradas y vuelve al candado.

**D8. Lugar en la pantalla.** Entre el mood por día de la semana y Year in Pixels: agrupa las dos tarjetas de patrones antes de la vista anual, y el botón "ver año" del calendario sigue haciendo scroll a Year in Pixels sin cambios.

## Risks / Trade-offs

- **Correlación leída como causa** → solo "días con" y "días sin", sin verbos de efecto ni recomendaciones, y se revisa el texto en los 5 idiomas.
- **Pocos datos al principio, sobre todo con el tope gratis de etiquetas** → la tarjeta es Premium, donde el tope es de 5 por día y 30 nombres, y el estado de datos insuficientes dice qué falta (etiquetar más días).
- **Etiquetas con distintas ortografías** → ya se normalizan al crearlas y al importar (`add-day-tags`); no se unifican sinónimos.
- **Fuga de nombres con el bloqueo** → un único camino de presentación, descripción accesible sin nombres y un test que lo vigila.
- **Umbrales demasiado bajos o altos** → viven juntos en `InsightsThresholds` y se ajustan tras probarlo con uso real.

## Migration Plan

Sin migración: el cálculo es en memoria sobre entradas ya guardadas. Se aplica después de publicar `add-day-tags` y archivar su spec `day-tags`. Revertir es quitar la tarjeta y su servicio.

## Open Questions

- ¿El texto de la tarjeta debería sugerir un siguiente paso ("etiqueta más días para ver patrones") o solo describir? Se propone el segundo, salvo en el estado de datos insuficientes.
- Si el uso real muestra que 90 días son pocos o muchos, ¿se añade un selector en un change aparte? Por ahora no.
