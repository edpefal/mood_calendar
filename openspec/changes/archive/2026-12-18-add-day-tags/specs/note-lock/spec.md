## ADDED Requirements

### Requirement: Con el bloqueo activo las etiquetas se ocultan
Con el bloqueo de notas activo, disponible y la sesión bloqueada, la app NO SHALL mostrar el nombre ni la cantidad de las etiquetas de ninguna entrada. En la tarjeta Saved y en el detalle del día SHALL mostrarse un solo marcador "Etiquetas bloqueadas" cuando la entrada tenga etiquetas. La píldora del Log SHALL decir solo "Etiquetas", sin cuenta. Abrir la hoja de etiquetas y su modo Editar SHALL pedir la autenticación del dispositivo, una sola vez por sesión desbloqueada. Las etiquetas SHALL mostrarse a través de un único camino, un `TagChips` hermano de `NoteText`, y un test SHALL fallar si otra pantalla de presentación lee las etiquetas de una entrada. El cruce de etiquetas con el ánimo (change `add-tag-insights`) SHALL ocultar los nombres con el mismo criterio. El mood, la fecha y las rachas SHALL seguir visibles.

#### Scenario: Saved con el bloqueo activo
- **WHEN** el usuario con el bloqueo activo y la sesión bloqueada abre un día con etiquetas
- **THEN** ve el marcador "Etiquetas bloqueadas" y ningún nombre ni cantidad

#### Scenario: Abrir la hoja bloqueada
- **WHEN** el usuario con la sesión bloqueada toca la píldora "Etiquetas"
- **THEN** la app pide la autenticación del dispositivo antes de mostrar el vocabulario

#### Scenario: Sesión desbloqueada
- **WHEN** el usuario ya desbloqueó las notas en esta sesión y abre la hoja de etiquetas
- **THEN** la hoja se abre sin pedir autenticarse otra vez

#### Scenario: Pantalla que lee etiquetas por su cuenta
- **WHEN** un archivo de presentación distinto de `TagChips` lee las etiquetas de una entrada
- **THEN** un test falla

#### Scenario: Sin código en el dispositivo
- **WHEN** el dispositivo no tiene código ni biometría
- **THEN** las etiquetas se muestran, igual que las notas
