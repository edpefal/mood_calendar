## MODIFIED Requirements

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
