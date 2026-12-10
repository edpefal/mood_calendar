## ADDED Requirements

### Requirement: Píldora de etiquetas en el Log
El Log SHALL mostrar una píldora "Etiquetas" junto a la píldora de nota, fija sobre Guardar, que abre la hoja de etiquetas. SHALL mostrar la cuenta de etiquetas del borrador cuando haya alguna. Las etiquetas elegidas SHALL formar parte del borrador del día y SHALL guardarse solo al tocar Guardar; elegirlas NO SHALL habilitar Guardar por sí solo, porque Guardar sigue exigiendo un mood. Con texto grande la píldora SHALL seguir siendo visible y tocable, y las dos píldoras SHALL poder apilarse. La píldora NO SHALL aparecer en el primer registro del onboarding.

#### Scenario: Píldora junto a la nota
- **WHEN** el usuario abre el Log
- **THEN** ve la píldora "Etiquetas" junto a la de nota y sobre el botón Guardar

#### Scenario: Etiquetas sin mood
- **WHEN** el usuario elige etiquetas pero no ha elegido un mood
- **THEN** Guardar sigue deshabilitado

#### Scenario: Texto grande
- **WHEN** el dispositivo usa texto grande
- **THEN** las dos píldoras siguen visibles y tocables, apiladas si no caben en una fila

### Requirement: Etiquetas en el estado Saved
La tarjeta Saved SHALL mostrar las etiquetas de la entrada como chips de solo lectura debajo de la categoría y la nota, y SHALL no mostrar nada cuando la entrada no tiene etiquetas. Abrir una fecha con entrada SHALL mostrar Saved con sus etiquetas. El botón Edit SHALL abrir la cuadrícula con el borrador ya con las etiquetas de la entrada.

#### Scenario: Saved con etiquetas
- **WHEN** el usuario guarda un día con dos etiquetas
- **THEN** la tarjeta Saved muestra los dos chips

#### Scenario: Saved sin etiquetas
- **WHEN** el usuario guarda un día sin etiquetas
- **THEN** la tarjeta Saved no muestra ningún chip ni espacio vacío para ellos
