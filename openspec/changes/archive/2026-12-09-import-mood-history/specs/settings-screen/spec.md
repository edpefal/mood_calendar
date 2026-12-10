## MODIFIED Requirements

### Requirement: Secciones y filas de Settings
Settings SHALL organizarse en cinco secciones, en este orden: Premium (la fila Premium y "Restaurar compras"), Reminders (recordatorio diario y hora), Privacy and data (exportar historial, importar historial justo debajo, y el interruptor de datos de uso anónimos), Appearance (tema) y Help (calificar, enviar comentarios, política de privacidad, términos y versión). Settings NO SHALL mostrar filas de mensaje del recordatorio, idioma, ícono de la app ni respaldo en la nube. Cada fila SHALL tener un ícono en un recuadro de color, su título, un detalle opcional y su control (interruptor, valor o flecha), con un área táctil de al menos 44 pt.

#### Scenario: Orden de las secciones
- **WHEN** el usuario abre Settings
- **THEN** ve las secciones Premium, Reminders, Privacy and data, Appearance y Help en ese orden

#### Scenario: Filas de datos
- **WHEN** el usuario mira la sección Privacy and data
- **THEN** ve la fila de importar historial justo debajo de la de exportar historial

#### Scenario: Filas descartadas
- **WHEN** el usuario recorre Settings
- **THEN** no hay filas de mensaje del recordatorio, idioma, ícono de la app ni respaldo

#### Scenario: Idioma de las filas
- **WHEN** el dispositivo está en alemán, francés, italiano, español o inglés
- **THEN** todos los títulos de sección y de fila se muestran en ese idioma
