# day-tags Specification

## Purpose
Etiquetas por día: cortas y elegidas por el usuario, que acompañan a la entrada de cada día, con topes, hoja para elegirlas, renombrarlas y borrarlas, y sin salir del dispositivo.
## Requirements
### Requirement: Una Mood Entry puede llevar etiquetas
Una Mood Entry SHALL poder llevar una lista ordenada de etiquetas, cada una un texto corto que el usuario elige o escribe. Las etiquetas SHALL guardarse en el dispositivo junto a la entrada, sin catálogo aparte. Las entradas guardadas antes de este cambio SHALL quedar sin etiquetas y sin ninguna migración. Una etiqueta SHALL pertenecer a la entrada, no a la fecha.

#### Scenario: Guardar con etiquetas
- **WHEN** el usuario guarda un Mood con las etiquetas "Exercise" y "Friends"
- **THEN** la entrada de ese día queda con esas dos etiquetas, en ese orden

#### Scenario: Entrada anterior
- **WHEN** el usuario abre un día guardado antes de que existieran las etiquetas
- **THEN** el día aparece sin etiquetas y sin ningún cambio en sus datos

### Requirement: El vocabulario son los nombres en uso
El vocabulario de etiquetas del usuario SHALL ser el conjunto de nombres distintos que aparecen en alguna entrada. NO SHALL existir una etiqueta que ninguna entrada use: al quitar una etiqueta de la última entrada que la tenía, SHALL dejar de existir y de contar para el tope total. Una etiqueta nueva SHALL existir solo desde que se guarda una entrada que la use.

#### Scenario: Quitar la última aparición
- **WHEN** el usuario quita "Coffee" del único día que la tiene y guarda
- **THEN** "Coffee" ya no aparece en el vocabulario ni cuenta para el tope total

#### Scenario: Crear sin guardar
- **WHEN** el usuario escribe una etiqueta nueva en la hoja pero cierra el Log sin guardar el día
- **THEN** la etiqueta no existe en el vocabulario

### Requirement: Normalización del nombre de una etiqueta
Al crear o importar una etiqueta, la app SHALL recortar los espacios de los extremos y reducir los espacios repetidos del medio a uno. SHALL comparar nombres sin distinguir mayúsculas ni acentos, de modo que "Gym", "gym " y "GYM" sean la misma etiqueta, y SHALL conservar la forma con que se escribió la primera vez. Un nombre vacío NO SHALL poder crearse. Un nombre NO SHALL pasar de 20 caracteres: al teclear no se acepta más texto, y al importar se corta a 20 sin descartar la etiqueta. Escribir un nombre que ya existe SHALL seleccionar la etiqueta existente sin mostrar un error ni crear otra. La app NO SHALL unificar sinónimos.

#### Scenario: Mayúsculas y espacios
- **WHEN** el vocabulario tiene "Gym" y el usuario escribe " gym  "
- **THEN** se selecciona "Gym" y no se crea otra etiqueta

#### Scenario: Acentos
- **WHEN** el vocabulario tiene "Café" y el usuario escribe "cafe"
- **THEN** se selecciona "Café"

#### Scenario: Nombre vacío
- **WHEN** el campo de nueva etiqueta está vacío o solo tiene espacios
- **THEN** la acción de crear está deshabilitada

#### Scenario: Nombre largo
- **WHEN** el usuario escribe más de 20 caracteres
- **THEN** el campo no acepta más texto a partir del carácter 20

### Requirement: Topes de etiquetas
Sin suscripción activa, la app SHALL permitir hasta 2 etiquetas por día; con suscripción activa, hasta 5 por día. El tope SHALL impedir agregar una etiqueta a un día que ya tiene tantas como el tope o más. La cantidad de nombres distintos NO SHALL estar limitada. Quitar una etiqueta de un día, renombrar y borrar NO SHALL bloquearse nunca. La app NO SHALL recortar, ocultar ni borrar por sí sola etiquetas existentes, aunque superen el tope (por ejemplo tras importar o tras vencer la suscripción). La hoja SHALL mostrar cuántas etiquetas lleva el día frente al tope, resaltar la cifra cuando esté llena y atenuar lo que ya no se puede agregar sin dejar de poder tocarlo.

#### Scenario: Tope por día sin suscripción
- **WHEN** el usuario sin suscripción tiene 2 etiquetas en el día e intenta agregar una tercera
- **THEN** la app no la agrega y se abre la hoja de suscripción

#### Scenario: Nombres sin tope
- **WHEN** el usuario tiene 40 nombres distintos en uso y crea uno nuevo en un día con espacio
- **THEN** la etiqueta se agrega

#### Scenario: Suscriptor
- **WHEN** un suscriptor tiene 4 etiquetas en el día y agrega una quinta
- **THEN** la etiqueta se agrega; una sexta no se agrega, no se abre la hoja de suscripción y la hoja explica el tope

#### Scenario: Vencimiento de la suscripción
- **WHEN** el vencimiento deja a un usuario con días de 5 etiquetas
- **THEN** conserva todas sus etiquetas y entradas; solo no puede agregar etiquetas por encima del tope gratuito

#### Scenario: Quitar con el día lleno
- **WHEN** un día supera el tope por día y el usuario quita una de sus etiquetas
- **THEN** la etiqueta se quita sin ningún aviso del tope

#### Scenario: Contador
- **WHEN** el usuario abre la hoja de un día con 2 etiquetas y sin suscripción
- **THEN** la hoja muestra "2 de 2 etiquetas este día" resaltado y las etiquetas que no están elegidas se ven atenuadas

### Requirement: Aviso de etiquetas sin guardar
Mientras las etiquetas del borrador difieran de las guardadas para ese día, la hoja SHALL indicar que las etiquetas se guardan con el día y que hay que tocar Guardar para conservarlas, y SHALL quitar el aviso cuando coincidan.

#### Scenario: Cambio sin guardar
- **WHEN** el usuario agrega una etiqueta en la hoja de un día ya guardado
- **THEN** la hoja muestra el aviso de que se guardan con el día

### Requirement: Al llegar al tope se ofrece la suscripción sin perder el borrador
Cuando un usuario sin suscripción toque una etiqueta, confirme un nombre nuevo o toque una sugerencia con el día ya en su tope, la app SHALL abrir la hoja de suscripción con `source` igual a `tags` y una cápsula de contexto "Más etiquetas con Premium", sin crear ni agregar nada y sin cambiar el mood, la fecha, la nota ni las etiquetas del borrador. Al completar una compra la hoja SHALL cerrarse y el usuario SHALL volver a la hoja de etiquetas con el borrador intacto, sin que la etiqueta pendiente se aplique sola. La hoja NO SHALL abrirse a un suscriptor: a este la hoja de etiquetas SHALL decirle que el día ya tiene el máximo de etiquetas y que quite una para agregar otra, junto al botón Hecho.

#### Scenario: Borrador intacto
- **WHEN** el usuario sin suscripción tiene un mood elegido, una nota escrita y 2 etiquetas, y toca una tercera
- **THEN** se abre la hoja de suscripción con la cápsula de etiquetas y, al cerrarla, el mood, la nota y las 2 etiquetas siguen igual

#### Scenario: Compra desde el tope
- **WHEN** el usuario completa la compra desde la hoja abierta por el tope
- **THEN** vuelve a la hoja de etiquetas con su borrador y la etiqueta que quería agregar sigue sin agregarse

### Requirement: Las etiquetas viajan con el borrador del Log
Las etiquetas elegidas en el Log SHALL formar parte del borrador del día, junto al mood y la nota, y SHALL escribirse en la entrada solo al guardar. Elegir una etiqueta NO SHALL crear ni modificar una entrada. Tocar Edit en el estado Saved o en el detalle de un día SHALL abrir el borrador con las etiquetas de esa entrada. Cambiar el mood de un día SHALL conservar sus etiquetas.

#### Scenario: Elegir sin guardar
- **WHEN** el usuario elige etiquetas y sale del Log sin tocar Guardar
- **THEN** ninguna entrada se crea ni se modifica

#### Scenario: Editar un día
- **WHEN** el usuario toca Edit en un día con las etiquetas "Work" y "Sleep"
- **THEN** el borrador abre con "Work" y "Sleep" ya elegidas

#### Scenario: Cambiar el mood
- **WHEN** el usuario cambia el mood de un día con etiquetas y guarda
- **THEN** el día conserva sus etiquetas

### Requirement: Hoja de etiquetas
La píldora "Etiquetas" del Log SHALL abrir una hoja que cubre el bottom bar, con las etiquetas del vocabulario como chips seleccionables, un campo "Nueva etiqueta" y un botón para cerrar. El orden SHALL ser: primero las etiquetas del día en el orden en que se eligieron, luego el resto del vocabulario por uso (la más usada primero, con desempate alfabético) y al final las sugerencias. Cada chip SHALL tener un área táctil de al menos 44 pt y una etiqueta de `Semantics`. La píldora SHALL mostrar la cuenta de etiquetas del día cuando haya alguna.

#### Scenario: Orden en la hoja
- **WHEN** el usuario abre la hoja de un día con "Work" elegida, y el vocabulario tiene "Sleep" usada 9 veces y "Coffee" usada 3
- **THEN** ve "Work", después "Sleep", después "Coffee" y al final las sugerencias

#### Scenario: Cuenta en la píldora
- **WHEN** el día tiene 2 etiquetas
- **THEN** la píldora muestra "Etiquetas · 2" (en el idioma del dispositivo)

### Requirement: Sugerencias de etiquetas
Mientras el vocabulario esté vacío o tenga espacio, la hoja SHALL ofrecer diez sugerencias en el idioma del dispositivo, como chips apagados: ejercicio, trabajo, sueño, amigos, familia, pareja, café, aire libre, estudio y descanso (con sus equivalentes en los cinco idiomas). Elegir una sugerencia SHALL convertirla en una etiqueta del usuario con su nombre guardado en ese idioma, que NO SHALL traducirse al cambiar el idioma del dispositivo. Solo las sugerencias elegidas SHALL contar para el tope total. Una sugerencia que el usuario ya tiene en su vocabulario NO SHALL mostrarse. Las sugerencias NO SHALL incluir términos de salud como "terapia", "medicación" o "periodo".

#### Scenario: Primera vez
- **WHEN** un usuario sin etiquetas abre la hoja con el dispositivo en español
- **THEN** ve las diez sugerencias en español y ninguna cuenta aún para el tope

#### Scenario: Elegir una sugerencia
- **WHEN** el usuario toca "Ejercicio" y guarda
- **THEN** "Ejercicio" es una etiqueta del usuario y deja de aparecer entre las sugerencias

#### Scenario: Cambio de idioma
- **WHEN** el usuario creó "Ejercicio" y luego cambia el dispositivo a inglés
- **THEN** su etiqueta sigue llamándose "Ejercicio" y las sugerencias aparecen en inglés

### Requirement: Renombrar y borrar etiquetas
La hoja SHALL tener un modo "Editar" desde el que el usuario puede renombrar o borrar una etiqueta de su vocabulario. Renombrar SHALL reescribir esa etiqueta en todas las entradas que la usan, en una sola operación; si el nuevo nombre ya existe (según la normalización), SHALL fusionar las dos etiquetas tras avisar y pedir confirmación, y una entrada que quedaría con el mismo nombre repetido SHALL conservarlo una sola vez. Borrar SHALL pedir confirmación indicando en cuántos días aparece, y SHALL quitar la etiqueta de todas las entradas sin borrar las entradas. Las dos operaciones SHALL volver a leer lo guardado inmediatamente antes de escribir, porque el reloj puede haber escrito mientras tanto, y NO SHALL estar sujetas a los topes.

#### Scenario: Renombrar
- **WHEN** el usuario renombra "Gym" a "Gimnasio" y esa etiqueta aparece en 12 días
- **THEN** los 12 días quedan con "Gimnasio" y ninguno con "Gym"

#### Scenario: Fusionar
- **WHEN** el usuario renombra "Gym" a "Ejercicio" y "Ejercicio" ya existe
- **THEN** la app avisa de la fusión, y tras confirmarla los días con "Gym" quedan con "Ejercicio" sin repetirlo en un día que tenía ambas

#### Scenario: Borrar
- **WHEN** el usuario borra "Coffee" y la confirmación dice que aparece en 5 días
- **THEN** los 5 días pierden la etiqueta y siguen con su mood y su nota

#### Scenario: Cancelar
- **WHEN** el usuario cancela la confirmación de borrar o de fusionar
- **THEN** ninguna entrada cambia

### Requirement: Las etiquetas se conservan al reescribir una entrada
Todo camino que reescriba una Mood Entry SHALL conservar las etiquetas existentes de esa entrada salvo que el usuario las cambie: guardar desde el Log, cambiar el mood, la elección del Apple Watch, el primer registro del onboarding sobre un día ya existente y la importación del historial. Un test SHALL recorrer esos caminos y fallar si alguno pierde las etiquetas.

#### Scenario: Elegir desde el reloj
- **WHEN** el usuario elige un mood desde el Apple Watch en un día con etiquetas
- **THEN** el día conserva sus etiquetas

#### Scenario: Importar sobre un día existente
- **WHEN** la importación toca un día del teléfono que ya tiene etiquetas
- **THEN** esas etiquetas se conservan

### Requirement: Las etiquetas se muestran como chips de solo lectura
La tarjeta Saved y el detalle del día SHALL mostrar las etiquetas de la entrada como chips pequeños en el orden en que se eligieron, que se acomodan en varias líneas con texto grande. Los chips NO SHALL tener ninguna acción al tocarlos: para cambiarlas se usa Edit. Cada chip SHALL llevar su texto como etiqueta de `Semantics`. El calendario NO SHALL mostrar ninguna señal de etiquetas en sus celdas.

#### Scenario: Detalle del día
- **WHEN** el usuario abre el detalle de un día con tres etiquetas
- **THEN** ve las tres como chips, sin ninguna acción al tocarlas

#### Scenario: Calendario sin cambios
- **WHEN** el usuario mira el calendario con días que tienen etiquetas
- **THEN** las celdas se ven igual que las de un día sin etiquetas

### Requirement: Sin etiquetas en el onboarding
El onboarding NO SHALL ofrecer etiquetas en ninguno de sus pasos, incluido el primer registro. Las etiquetas SHALL estar disponibles en el Log desde el siguiente registro.

#### Scenario: Primer registro
- **WHEN** el usuario llega al paso del primer registro del onboarding
- **THEN** no ve la píldora de etiquetas

### Requirement: Las etiquetas no salen del dispositivo
La app NO SHALL enviar a analíticas ni a reportes de fallos ningún nombre de etiqueta ni la cantidad de etiquetas. Las etiquetas SHALL salir del almacenamiento local únicamente dentro del archivo de historial que el usuario exporta.

#### Scenario: Guardar con etiquetas
- **WHEN** el usuario guarda un día con etiquetas
- **THEN** el evento de analíticas no lleva los nombres ni la cantidad de etiquetas

### Requirement: Textos localizados y accesibles de las etiquetas
Todos los textos de las etiquetas (píldora, hoja, campo, sugerencias, modo Editar, confirmaciones, marcador de bloqueo y cápsula de suscripción) SHALL existir en inglés, español, alemán, francés e italiano. Los mensajes con una cantidad de días SHALL usar la forma singular o plural correcta de cada idioma. Todo control interactivo SHALL tener una etiqueta de `Semantics`.

#### Scenario: Idioma del dispositivo
- **WHEN** el dispositivo está en alemán, francés, italiano, español o inglés
- **THEN** todos los textos de las etiquetas se muestran en ese idioma

#### Scenario: Un solo día
- **WHEN** la confirmación de borrar indica que la etiqueta aparece en 1 día
- **THEN** el mensaje usa la forma singular del idioma

