## ADDED Requirements

### Requirement: El reloj conserva las etiquetas del día
Cuando una elección del Apple Watch reescriba la entrada de hoy, el iPhone SHALL conservar las etiquetas que esa entrada ya tenía, igual que conserva su nota. El reloj NO SHALL mostrarlas, editarlas ni enviarlas, y el contrato de la elección NO SHALL llevar etiquetas. Un test SHALL fallar si elegir un mood desde el reloj borra las etiquetas del día.

#### Scenario: Elegir un mood en un día con etiquetas
- **WHEN** el usuario elige desde el reloj un mood para hoy y hoy ya tiene las etiquetas "Work" y "Sleep"
- **THEN** la entrada de hoy conserva "Work" y "Sleep"

#### Scenario: Contrato sin etiquetas
- **WHEN** el reloj manda una elección
- **THEN** la elección contiene el id, la fecha local, el mood y la hora de elección, y ninguna etiqueta
