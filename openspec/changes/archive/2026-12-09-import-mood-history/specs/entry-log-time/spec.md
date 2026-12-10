## MODIFIED Requirements

### Requirement: La hora de registro no sale del dispositivo
La app NO SHALL enviar la hora de registro a ningún servicio: NO SHALL incluirse en ningún evento de analíticas o de fallos. Solo SHALL salir del almacenamiento local dentro del archivo de historial que el usuario exporta, cuyo destino elige él.

#### Scenario: Exportar el historial
- **WHEN** el usuario exporta su historial
- **THEN** el archivo contiene la hora de registro de las entradas que la tienen y la app no lo envía por su cuenta a ningún destino

#### Scenario: Evento de guardar
- **WHEN** se guarda un Mood y se envía el evento de mood guardado
- **THEN** el evento no lleva la hora de registro
