## Purpose

Permite al usuario recuperar su historial de Mood Entries a partir de un archivo exportado por Mood Calendar, por ejemplo al cambiar de teléfono o de sistema, sin destruir lo que ya tiene en el dispositivo.
## Requirements
### Requirement: Elegir un archivo para importar
Al tocar "Importar historial", la app SHALL abrir el selector de archivos del sistema y NO SHALL pedir permisos de almacenamiento. Si el usuario cierra el selector sin elegir, la app NO SHALL mostrar error ni cambiar ningún dato. Mientras hay una importación en curso, la fila SHALL mostrarlo y estar deshabilitada.

#### Scenario: Abrir el selector
- **WHEN** el usuario toca "Importar historial"
- **THEN** se abre el selector de archivos del sistema

#### Scenario: Selector cancelado
- **WHEN** el usuario cierra el selector sin elegir un archivo
- **THEN** la app permanece en Settings sin mensajes y la fila vuelve a estar disponible

#### Scenario: Importación en curso
- **WHEN** hay una importación en curso y el usuario vuelve a tocar la fila
- **THEN** no se inicia otra importación

### Requirement: Validación del archivo antes de tocar datos
La app SHALL validar el archivo completo antes de escribir nada. SHALL aceptar los archivos de historial de Mood Calendar con `formatVersion` 1, 2 o 3. Si el archivo no se puede leer, no es JSON en UTF-8, no tiene esa estructura o supera 10 MB, SHALL informar que no es un historial válido de Mood Calendar. Si su `formatVersion` es mayor que 3, SHALL informar que hay que actualizar la app. En ambos casos NO SHALL cambiar ningún dato.

#### Scenario: Archivo ajeno
- **WHEN** el usuario elige un archivo que no es un historial de Mood Calendar
- **THEN** la app muestra el mensaje de archivo no válido y las entradas no cambian

#### Scenario: Versión más nueva
- **WHEN** el archivo tiene `formatVersion` 4
- **THEN** la app pide actualizar Mood Calendar y las entradas no cambian

#### Scenario: Archivo de la versión 1
- **WHEN** el usuario elige un archivo con `formatVersion` 1
- **THEN** la app lo acepta y las entradas importadas quedan sin hora de registro

#### Scenario: Archivo de la versión 2
- **WHEN** el usuario elige un archivo con `formatVersion` 2
- **THEN** la app lo acepta y las entradas importadas quedan sin etiquetas

#### Scenario: Archivo demasiado grande
- **WHEN** el archivo supera 10 MB
- **THEN** la app muestra el mensaje de archivo no válido sin intentar interpretarlo

### Requirement: Entradas que se pueden importar
Una entrada del archivo SHALL importarse solo si su fecha es una fecha de calendario real en formato `YYYY-MM-DD` no posterior a hoy, su mood es el id de un Mood del catálogo y su nota es texto o nula. Las demás SHALL omitirse y contarse como omitidas, sin impedir que se importen el resto y sin sustituir un mood desconocido por otro. Si el archivo repite una fecha, SHALL valer la última entrada válida. Una hora de registro ausente, nula o ilegible SHALL dejar la entrada sin hora, sin omitirla. Las etiquetas de una entrada (`tags`) SHALL leerse como una lista de textos: cada nombre SHALL normalizarse con las reglas de las etiquetas (espacios recortados y reducidos, sin vacíos, cortado a 20 caracteres sin descartar la etiqueta, y una sola vez si se repite en la misma entrada), y si coincide, sin distinguir mayúsculas ni acentos, con una etiqueta que el dispositivo ya tiene SHALL usarse la forma del dispositivo. Un valor de `tags` ausente, nulo o que no sea una lista de textos SHALL dejar la entrada sin etiquetas, sin omitirla. Los topes de etiquetas NO SHALL recortar lo importado. La app SHALL derivar de su catálogo todo dato interno del mood que el archivo no contiene.

#### Scenario: Mood desconocido
- **WHEN** el archivo tiene una entrada con un mood que la app no reconoce
- **THEN** esa entrada se omite y se cuenta, y las demás se importan

#### Scenario: Fecha inválida o futura
- **WHEN** una entrada tiene la fecha `2026-02-30` o una fecha posterior a hoy
- **THEN** esa entrada se omite y se cuenta

#### Scenario: Fecha repetida
- **WHEN** el archivo trae dos entradas válidas para el mismo día
- **THEN** solo se tiene en cuenta la última

#### Scenario: Etiquetas con otra forma
- **WHEN** el dispositivo tiene "Gym" y el archivo trae una entrada con "gym" y "  Café  "
- **THEN** la entrada queda con "Gym" y "Café"

#### Scenario: Más etiquetas que el tope
- **WHEN** el archivo trae un día con 5 etiquetas y el usuario no tiene suscripción
- **THEN** el día se importa con las 5 etiquetas

#### Scenario: Etiquetas ilegibles
- **WHEN** una entrada válida trae `tags` con un valor que no es una lista de textos
- **THEN** la entrada se importa sin etiquetas

#### Scenario: Hora de registro ilegible
- **WHEN** una entrada válida trae una hora de registro que no se puede interpretar
- **THEN** la entrada se importa sin hora de registro

### Requirement: El teléfono gana ante una fecha existente
Para una fecha sin entrada en el dispositivo, la app SHALL añadir la entrada del archivo con su mood, nota, hora de registro y etiquetas. Para una fecha que ya tiene entrada, NO SHALL cambiar su mood, ni reemplazar o borrar su nota, ni cambiar su hora de registro, ni reemplazar o quitar sus etiquetas. La excepción de la nota: si la entrada local no tiene nota, el archivo trae una nota no vacía y el mood es el mismo, SHALL completar la nota. La excepción de las etiquetas: si la entrada local no tiene etiquetas, el archivo trae etiquetas y el mood es el mismo, SHALL completar las etiquetas. La importación NO SHALL borrar ninguna entrada.

#### Scenario: Fecha nueva
- **WHEN** el archivo trae una entrada de un día sin registro en el dispositivo
- **THEN** ese día queda con el mood, la nota y la hora de registro del archivo

#### Scenario: Mismo día con otro mood
- **WHEN** el dispositivo tiene `happy` sin nota para un día y el archivo trae `sad` con nota para ese día
- **THEN** el día sigue con `happy` y sin nota

#### Scenario: Completar la nota
- **WHEN** el dispositivo tiene `calm` sin nota para un día y el archivo trae `calm` con la nota "Quiet day"
- **THEN** la entrada queda con `calm` y la nota "Quiet day", con su hora de registro local sin cambios

#### Scenario: Completar las etiquetas
- **WHEN** el dispositivo tiene `calm` sin etiquetas para un día y el archivo trae `calm` con las etiquetas "Work" y "Sleep"
- **THEN** la entrada queda con "Work" y "Sleep"

#### Scenario: Etiquetas distintas
- **WHEN** el dispositivo y el archivo traen el mismo mood con etiquetas distintas para un día
- **THEN** se conservan las etiquetas del dispositivo

#### Scenario: Notas distintas
- **WHEN** el dispositivo y el archivo traen el mismo mood con notas distintas para un día
- **THEN** se conserva la nota del dispositivo

#### Scenario: Importar dos veces
- **WHEN** el usuario importa un archivo y luego vuelve a importar el mismo
- **THEN** la segunda vez no hay nada nuevo y ningún dato cambia

### Requirement: Resumen y confirmación antes de importar
Con un archivo válido que tenga algo que añadir o completar, la app SHALL mostrar antes de escribir un resumen con cuántas entradas se añadirán, a cuántas se les completará la nota, cuántas se conservan como están en el dispositivo y cuántas se omiten por no ser válidas, y SHALL pedir confirmación. El resumen NO SHALL mostrar notas, moods ni fechas concretas. Si el usuario cancela, NO SHALL cambiar nada. Si no hay nada que añadir ni completar, SHALL informarlo, incluyendo las omitidas, sin pedir confirmación. Las reglas de combinación SHALL aplicarse sobre las entradas que existan en el momento de confirmar.

#### Scenario: Confirmar
- **WHEN** el usuario confirma el resumen
- **THEN** la app importa las entradas y muestra cuántas añadió y cuántas notas completó

#### Scenario: Cancelar
- **WHEN** el usuario cancela el resumen
- **THEN** ningún dato cambia

#### Scenario: Nada nuevo
- **WHEN** todas las entradas válidas del archivo ya están en el dispositivo
- **THEN** la app informa que no hay nada nuevo para importar

#### Scenario: El día cambia mientras el resumen está abierto
- **WHEN** el Apple Watch registra el mood de hoy con el resumen abierto y el archivo también trae hoy
- **THEN** al confirmar se conserva la entrada del reloj según las reglas de combinación

### Requirement: La app refleja lo importado
Al terminar una importación que cambió datos, el calendario, el Log, Insights y las rachas SHALL reflejar las entradas importadas sin reiniciar la app, y en iOS el Apple Watch SHALL recibir el estado actualizado. La importación NO SHALL cambiar de pestaña, pedir una calificación ni abrir la hoja de suscripción. Si la escritura falla, la app SHALL mostrar un mensaje de error y dejar la fila disponible.

#### Scenario: Calendario e Insights
- **WHEN** termina una importación con entradas de meses anteriores
- **THEN** el calendario y Insights las muestran sin reiniciar la app

#### Scenario: Entrada de hoy en el reloj
- **WHEN** la importación añade la entrada de hoy en un iPhone con Apple Watch
- **THEN** el iPhone publica al reloj el mood de hoy

#### Scenario: Sin pedidos ni ofertas
- **WHEN** la importación añade entradas suficientes para cumplir el umbral del pedido de calificación
- **THEN** no se pide la calificación ni se abre la hoja de suscripción

#### Scenario: Falla al guardar
- **WHEN** la escritura de las entradas falla
- **THEN** la app muestra un mensaje de error y la fila vuelve a estar disponible

### Requirement: Importar es gratis y no muestra contenido
Importar SHALL estar disponible sin suscripción. Las entradas con moods premium SHALL importarse aunque el usuario no los tenga desbloqueados, sin desbloquear esos moods para entradas nuevas. Con el bloqueo de notas activo, importar NO SHALL pedir autenticación, y las notas importadas SHALL quedar ocultas como las demás.

#### Scenario: Mood premium sin suscripción
- **WHEN** un usuario sin suscripción importa una entrada con un mood premium
- **THEN** la entrada se importa y el mood sigue bloqueado para registros nuevos

#### Scenario: Bloqueo de notas activo
- **WHEN** el bloqueo está activo, la sesión está bloqueada y el usuario importa un archivo con notas
- **THEN** no se pide autenticación y las notas importadas se ven ocultas

### Requirement: La importación es local y no filtra el contenido
La importación SHALL ocurrir por completo en el dispositivo. La app NO SHALL enviar eventos de analíticas por la importación, y ningún registro de errores o de fallos SHALL incluir contenido del archivo (notas, moods o fechas), tampoco cuando el archivo está mal formado.

#### Scenario: Archivo mal formado con notas
- **WHEN** el usuario elige un JSON cortado que contiene notas
- **THEN** ningún reporte de fallos ni registro incluye texto del archivo

#### Scenario: Importación exitosa
- **WHEN** una importación termina con éxito
- **THEN** no se envía ningún evento a analíticas

### Requirement: Textos localizados y accesibles de la importación
Los textos de la fila, del resumen y de los mensajes SHALL mostrarse en el idioma del dispositivo entre inglés, español, alemán, francés e italiano, con inglés como respaldo. La fila y las acciones del resumen SHALL exponer etiquetas de `Semantics` que describan su acción y, en la fila, el estado de importando.

#### Scenario: Dispositivo en francés
- **WHEN** el idioma del dispositivo es francés y el usuario importa un archivo
- **THEN** la fila, el resumen y el resultado se muestran en francés

#### Scenario: Lector de pantalla
- **WHEN** un lector de pantalla recorre Settings
- **THEN** la fila de importar se anuncia con una etiqueta que describe su acción

