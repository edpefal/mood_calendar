## MODIFIED Requirements

### Requirement: Contenido del archivo exportado
El archivo SHALL ser JSON codificado en UTF-8 y SHALL incluir en su raíz la versión del formato (`formatVersion`, valor 3), la fecha y hora de generación en UTC (`generatedAt`), la cantidad de entradas (`entryCount`) y la lista de entradas (`entries`) ordenada por fecha ascendente. Cada entrada SHALL contener únicamente la fecha (`date`, formato `YYYY-MM-DD`), el id estable del mood (`mood`, por ejemplo `calm`), la nota (`note`, nula si no hay) y la hora de registro (`loggedAt`, hora local sin zona horaria en formato ISO 8601, nula si la entrada no la tiene) y sus etiquetas (`tags`, lista de nombres en el orden en que se eligieron en el día, vacía si no tiene). El archivo NO SHALL incluir `intensity` ni rutas de assets.

#### Scenario: Estructura de una entrada
- **WHEN** se exporta una Mood Entry del 2026-04-02 con mood calm, nota "Quiet day", hora de registro 21:02 de ese día y las etiquetas "Exercise" y "Friends"
- **THEN** la entrada exportada es `{"date": "2026-04-02", "mood": "calm", "note": "Quiet day", "loggedAt": "2026-04-02T21:02:00.000", "tags": ["Exercise", "Friends"]}`

#### Scenario: Entrada sin nota
- **WHEN** se exporta una Mood Entry sin nota
- **THEN** su campo `note` es nulo

#### Scenario: Entrada sin hora de registro
- **WHEN** se exporta una Mood Entry sin hora de registro
- **THEN** su campo `loggedAt` es nulo

#### Scenario: Entrada sin etiquetas
- **WHEN** se exporta una Mood Entry sin etiquetas
- **THEN** su campo `tags` es una lista vacía

#### Scenario: Orden de las entradas
- **WHEN** el usuario tiene entradas de varios días guardadas en cualquier orden
- **THEN** `entries` queda ordenada por `date` ascendente y `entryCount` coincide con su longitud

#### Scenario: Moods premium bloqueados
- **WHEN** el historial incluye una entrada de un mood premium que el usuario ya no tiene desbloqueado
- **THEN** la entrada se exporta igualmente con su mood

#### Scenario: Mood no reconocido
- **WHEN** una Mood Entry guardada tiene un mood que la app no reconoce
- **THEN** se exporta con el valor tal como estaba guardado, sin sustituirlo por otro mood
