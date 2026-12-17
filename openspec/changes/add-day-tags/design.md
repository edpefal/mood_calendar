## Context

Una `MoodEntry` guarda `date`, `mood`, `note?`, `intensity` y `loggedAt?`, y vive en Hive con la fecha (`YYYY-MM-DD`) como clave: una entrada por fecha. `MoodRepositoryImpl.saveMood` y `saveMoods` **reconstruyen el `MoodModel` campo por campo**, así que cualquier camino que arme un `MoodEntry` sin un campo nuevo lo borra en silencio. Los caminos que escriben entradas son el Log, el reloj (`ProcessWatchInboxUseCase`, que ya conserva la nota con `existing?.note`), el primer registro del onboarding y la importación de historial.

Las etiquetas salen del análisis de competidores `aso/competitors/2026-11-29.md` (20 menciones en 3 apps: Daylio, DailyBean y How We Feel las ligan a descubrir patrones). Este change es el bloque 1; el cruce con el ánimo es `add-tag-insights` (bloque 2, aparte).

## Goals / Non-Goals

**Goals:**
- Registrar hasta unas pocas etiquetas de contexto por día y verlas en Saved y en el detalle del día.
- Que las etiquetas sobrevivan a todo camino que reescribe una entrada (reloj, cambio de mood, importación).
- Tratarlas como contenido del usuario, igual que la nota: bloqueo de notas, exportación e importación, sin analíticas.
- Dejar abierta la puerta a varios registros al día sin migrar nada.

**Non-Goals:**
- El cruce etiqueta × ánimo en Insights (`add-tag-insights`).
- Filtro o búsqueda por etiqueta, y cualquier cambio en las celdas del calendario.
- Etiquetas en el reloj (solo se conservan), en el onboarding o en Ajustes.
- Un catálogo de etiquetas con ids, sincronización o sugerencias inteligentes.

## Decisions

**D1. Las etiquetas son texto dentro de la entrada.** `MoodEntry.tags` (`HiveField(5)`, opcional, sin migración, como `loggedAt`). Alternativa descartada: una caja de catálogo con ids. Renombrar y borrar serían más baratos, pero habría que reconstruir el catálogo al importar y es casi un feature aparte. Si el vocabulario crece, migrar después es posible porque las entradas ya llevan los nombres.

**D2. El vocabulario son los nombres en uso.** No hay etiquetas huérfanas ni catálogo. Una etiqueta que ya no aparece en ninguna entrada deja de existir y de contar para el tope. No se puede "crear" una etiqueta sin usarla en un día. No existe borrar entradas en la app, así que el vocabulario solo se reduce quitando una etiqueta de un día, renombrando con fusión o borrándola desde la hoja.

**D3. Las etiquetas viajan con el borrador del Log.** Se eligen en la hoja y se escriben en la entrada solo al tocar Guardar, como la nota. Evita crear una entrada sin mood. Edit en Saved y en el detalle del día abre el mismo borrador con sus etiquetas.

**D4. Normalización del nombre** (al teclear y en la importación): recortar los extremos y reducir los espacios repetidos a uno; comparar sin distinguir mayúsculas ni acentos y conservar la forma de la primera vez; vacío no se puede crear; no se acepta más de 20 caracteres al teclear (la importación corta a 20 sin descartar); un duplicado selecciona la existente sin error. No se unifican sinónimos ni `ß` con `ss`.

**D5. Topes.** Gratis: 2 por día. Premium: 5 por día. Nombre de hasta 20 caracteres para todos. No hay tope de nombres distintos: se probó un tope de 10 y 30 y confundía, porque el del día se alcanza antes y el de nombres cuenta etiquetas aún sin guardar.
- Quitar una etiqueta de un día, renombrar y borrar **nunca** se bloquean.
- El tope por día frena agregar a un día que ya tiene tantas (o más).
- Nada se recorta ni se oculta solo (como `unlocked`, que nunca reescribe lo histórico).

**D6. Qué pasa al tocar el tope.** Se abre `showPremiumSheet` con `source` = `tags` y una cápsula "Más etiquetas con Premium" (el patrón del mood bloqueado). El borrador queda intacto. Tocar una etiqueta o sugerencia con el día lleno abre la hoja y no agrega nada; a un suscriptor, que ya la tiene, la hoja de etiquetas le explica el tope junto a Hecho. El contador resalta el tope del día y atenúa lo que no se puede agregar. Si compra, vuelve a la hoja de etiquetas sin aplicar sola la etiqueta pendiente. Como las etiquetas se guardan con el día, la hoja avisa mientras el borrador difiera de lo guardado.

**D7. Sugerencias.** Diez, en el idioma del dispositivo (ver el apéndice). Aparecen como chips apagados; al elegir una pasa a ser una etiqueta del usuario con su nombre guardado y no se traduce al cambiar el idioma. Solo las elegidas gastan cupo. Salen de la lista cuando el usuario ya tiene esa etiqueta. Sin términos de salud ("terapia", "medicación", "periodo").

**D8. Bloqueo de notas.** Las etiquetas son contenido bloqueado. Un `TagChips` hermano de `NoteText` es el único camino para mostrarlas, con un test que falla si otra pantalla lee `.tags`. Con el bloqueo activo y la sesión bloqueada:
- Saved y el detalle muestran un solo marcador "Etiquetas bloqueadas", sin contar.
- La píldora del Log solo dice "Etiquetas".
- Abrir la hoja y el modo Editar piden desbloquear, una vez por sesión (como exportar).

**D9. El reloj solo las conserva.** `ProcessWatchInboxUseCase` copia `existing?.tags` igual que la nota. El reloj no las muestra ni las edita ni las manda. Un test lo vigila. Cambiar el mood desde el Log o el reloj conserva las etiquetas, a diferencia de `loggedAt`.

**D10. Exportación e importación.** Formato v3: cada entrada lleva `tags` (lista, vacía si no tiene), en el orden del día. v1 y v2 se siguen leyendo. En la importación, "el teléfono gana": se añaden fechas sin entrada con sus etiquetas, y si la fecha existe con el mismo mood y sin etiquetas se completan, igual que la nota. Los nombres del archivo se normalizan con D4 y, si coinciden con uno que el teléfono ya tiene, se usa la forma del teléfono. Repetidos dentro de una entrada se dejan una vez. **Los topes no recortan lo importado.** El resumen sigue siendo solo conteos (puede añadir cuántas entradas traen etiquetas), nunca nombres.

**D11. Renombrar y borrar** viven en la misma hoja, con un modo "Editar", y operan reescribiendo las entradas en un solo lote (`saveMoods`), **volviendo a planificar** sobre lo guardado porque el reloj puede escribir mientras tanto. Renombrar a un nombre que ya existe fusiona, con aviso. Borrar pide confirmación e indica en cuántos días aparece; las entradas no se tocan. Requiere desbloquear si el bloqueo está activo.

**D12. Orden.** En la hoja: primero las del día, luego el resto por uso (la más usada primero, desempate alfabético) y al final las sugerencias. En un día (Saved, detalle) y en la exportación: el orden en que se eligieron.

**D13. Chips de solo lectura** en Saved y en el detalle. Sin acción al tocar (el filtro es otro change). Cada chip lleva su texto como `Semantics` y se acomodan en varias líneas con texto grande. El calendario no cambia.

**D14. Fuera del onboarding.** El paso 4 no ofrece etiquetas; aparecen en el Log desde el segundo registro.

**D15. La hoja de suscripción no cambia** en este bloque, salvo la cápsula de contexto de D6. El beneficio de Insights se actualiza en el bloque 2.

**D16. Analíticas.** Solo `store_opened` con `source` = `tags` y el parámetro booleano `has_tags` en el evento de guardar (junto a `has_note`). Ningún nombre ni conteo de etiquetas viaja. Hay que añadir `has_tags` a `analyticsParameterAllowlist` y `tags` a los valores de `source`, y reflejarlo en el spec `usage-analytics`. Los nombres de etiqueta entran en `blockedContextKeys` de fallos. La declaración de privacidad no cambia.

## Risks / Trade-offs

- **Un camino de guardado que arma `MoodEntry` sin `tags` las borra en silencio** → un test que recorre todos los caminos (Log, reloj, cambio de mood, importación, onboarding) y falla si alguno pierde las etiquetas, y el uso de `copyWith` en vez de constructores nuevos.
- **Texto como clave: renombrar toca muchas entradas** → un solo lote con volver a planificar; la fusión se avisa antes de confirmar.
- **Las etiquetas revelan contenido sensible** (p. ej. "terapia" que escribe el propio usuario) → D8, un solo camino para mostrarlas y un test.
- **La píldora "Étiquettes · 2" no cabe junto a la de la nota sin recortar el texto** → va debajo de la de nota; la cuadrícula, que se desplaza, cede esa altura.
- **Un vocabulario libre se llena de variantes** → el tope por día y la normalización de D4/D5; los sinónimos no se unifican.
- **Los topes frenan una función nueva** → no quitan nada existente; el tope total solo frena crear nombres nuevos.
- **El bloque 1 sale sin el cruce**, que es el motivo más fuerte para pagar → los topes dan una razón más débil; mitigarlo con pocas semanas entre ambas versiones.

## Migration Plan

Sin migración: `HiveField(5)` opcional, las entradas anteriores quedan con `tags` nulo. Una versión anterior de la app que lea datos con etiquetas simplemente las ignora. El formato de exportación pasa a v3 y la importación sigue leyendo v1 y v2. Retroceder el change deja las etiquetas guardadas inertes en Hive, sin pérdida de lo demás.

## Apéndice: textos

**Sugerencias** (≤ 20 caracteres):

| en | es | de | fr | it |
|---|---|---|---|---|
| Exercise | Ejercicio | Sport | Sport | Sport |
| Work | Trabajo | Arbeit | Travail | Lavoro |
| Sleep | Sueño | Schlaf | Sommeil | Sonno |
| Friends | Amigos | Freunde | Amis | Amici |
| Family | Familia | Familie | Famille | Famiglia |
| Partner | Pareja | Partner | Couple | Partner |
| Coffee | Café | Kaffee | Café | Caffè |
| Outdoors | Aire libre | Draußen | Plein air | All'aperto |
| Study | Estudio | Lernen | Études | Studio |
| Rest | Descanso | Erholung | Repos | Riposo |

**Interfaz** (ajustar el tono a los strings existentes):

| Texto | en | es | de | fr | it |
|---|---|---|---|---|---|
| Píldora | Tags | Etiquetas | Tags | Étiquettes | Tag |
| Píldora con cuenta | Tags · 2 | Etiquetas · 2 | Tags · 2 | Étiquettes · 2 | Tag · 2 |
| Título de la hoja | Tags for this day | Etiquetas del día | Tags für diesen Tag | Étiquettes du jour | Tag del giorno |
| Campo nuevo | New tag | Nueva etiqueta | Neuer Tag | Nouvelle étiquette | Nuovo tag |
| Sugerencias | Suggestions | Sugerencias | Vorschläge | Suggestions | Suggerimenti |
| Cerrar | Done | Listo | Fertig | Terminé | Fatto |
| Modo edición | Edit | Editar | Bearbeiten | Modifier | Modifica |
| Renombrar | Rename | Renombrar | Umbenennen | Renommer | Rinomina |
| Borrar | Delete | Borrar | Löschen | Supprimer | Elimina |
| Confirmar borrar | Remove "{name}" from {n} days? Your entries stay. | ¿Quitar «{name}» de {n} días? Tus entradas se quedan. | „{name}“ aus {n} Tagen entfernen? Deine Einträge bleiben erhalten. | Retirer « {name} » de {n} jours ? Vos entrées restent. | Rimuovere «{name}» da {n} giorni? Le tue voci restano. |
| Fusionar | "{name}" already exists. Merge them? | «{name}» ya existe. ¿Fusionarlas? | „{name}“ gibt es schon. Zusammenführen? | « {name} » existe déjà. Les fusionner ? | «{name}» esiste già. Unirli? |
| Marcador bloqueado | Tags locked | Etiquetas bloqueadas | Tags gesperrt | Étiquettes verrouillées | Tag bloccati |
| Cápsula del tope | More tags with Premium | Más etiquetas con Premium | Mehr Tags mit Premium | Plus d'étiquettes avec Premium | Più tag con Premium |
| Motivo de desbloqueo | Unlock to see your tags | Desbloquea para ver tus etiquetas | Entsperre, um deine Tags zu sehen | Déverrouillez pour voir vos étiquettes | Sblocca per vedere i tag |

"{n} días" necesita su forma singular ("1 día", "1 Tag", "1 jour", "1 giorno"): un getter con función, como `formatFullDate`, no una cadena fija.
