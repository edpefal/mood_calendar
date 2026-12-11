## ADDED Requirements

### Requirement: Etiquetas y ánimo
La pestaña Insights SHALL mostrar una tarjeta "Etiquetas y ánimo" entre el mood por día de la semana y Year in Pixels. Para cada una de las etiquetas más usadas en los últimos 90 días que terminan hoy (hasta 5, ordenadas por días con la etiqueta de mayor a menor y, en empate, alfabéticamente) la tarjeta SHALL mostrar el nombre, el número de días con la etiqueta y el reparto por categoría de esos días, junto al reparto por categoría de los días del mismo rango sin esa etiqueta, en porcentaje y con el nombre de cada categoría legible sin depender del color. El cálculo SHALL hacerse en el dispositivo a partir de la categoría del Mood de cada entrada (ADR 0003) y NUNCA de `intensity`.

Una etiqueta SHALL aparecer solo si tiene al menos 4 días con ella y al menos 4 días sin ella en el rango, y la tarjeta SHALL mostrar el estado de datos insuficientes cuando el rango tenga menos de 14 entradas o ninguna etiqueta cumpla ese mínimo; en ese estado SHALL invitar a etiquetar más días. Las comparaciones SHALL decir "días con" y "días sin" y NO SHALL afirmar ni insinuar que una etiqueta causa un ánimo, ni presentar una categoría como mejor o peor que otra. Un día cuenta una vez por etiqueta, con la categoría del Mood de esa entrada.

#### Scenario: Etiqueta con datos suficientes
- **WHEN** en los últimos 90 días hay 20 entradas, 6 con la etiqueta "Ejercicio" (4 Positive y 2 Peaceful) y 14 sin ella
- **THEN** la tarjeta muestra "Ejercicio · 6 días" con Positive 67% y Peaceful 33% y, al lado, el reparto de los 14 días sin ella

#### Scenario: Orden y tope de etiquetas
- **WHEN** hay siete etiquetas que cumplen el mínimo
- **THEN** la tarjeta muestra las cinco con más días con ellas, en orden descendente y alfabético en empate

#### Scenario: Etiqueta que casi siempre está
- **WHEN** una etiqueta está en todos los días del rango salvo 2
- **THEN** esa etiqueta no se muestra, porque no hay con qué compararla

#### Scenario: Pocos datos
- **WHEN** el rango tiene 10 entradas, o ninguna etiqueta llega a 4 días con y 4 sin ella
- **THEN** la tarjeta muestra el estado de datos insuficientes, sin gráficas, que invita a etiquetar más días

#### Scenario: Sin etiquetas
- **WHEN** el usuario nunca ha usado una etiqueta
- **THEN** la tarjeta muestra el estado de datos insuficientes con la invitación a etiquetar

#### Scenario: Sin juicio de valor
- **WHEN** una etiqueta tiene más días Hard que Positive
- **THEN** la tarjeta solo muestra los porcentajes y sus nombres, sin flechas, colores de aprobación ni texto que la califique

### Requirement: Etiquetas y ánimo con el bloqueo de notas
Con el bloqueo de notas activo y la sesión bloqueada, la tarjeta "Etiquetas y ánimo" NO SHALL mostrar el nombre de ninguna etiqueta ni su número de días; SHALL mostrar el marcador de etiquetas bloqueadas con la acción de desbloquear, que usa la autenticación del dispositivo, y al desbloquear SHALL mostrar los datos. Los nombres de las etiquetas SHALL mostrarse por un único camino, el mismo de las demás pantallas, y NO SHALL salir en la descripción accesible mientras el bloqueo oculte las etiquetas.

#### Scenario: Insights con el bloqueo activo
- **WHEN** un suscriptor con el bloqueo activo y la sesión bloqueada abre Insights
- **THEN** la tarjeta muestra "Etiquetas bloqueadas" y una acción para desbloquear, sin ningún nombre ni número de días

#### Scenario: Desbloquear desde la tarjeta
- **WHEN** el usuario toca desbloquear y se autentica
- **THEN** la tarjeta muestra las etiquetas y sus repartos

#### Scenario: Descripción accesible
- **WHEN** el bloqueo oculta las etiquetas
- **THEN** la descripción accesible de la tarjeta dice que las etiquetas están bloqueadas y no nombra ninguna

## MODIFIED Requirements

### Requirement: Contenido de la pestaña Insights
La pestaña Insights SHALL mostrar, de arriba abajo: el resumen del mes en curso (días con entrada, distribución por categoría, mood más frecuente), la racha actual y la mejor racha, la tendencia por rango, el mood por día de la semana, las etiquetas y el ánimo y Year in Pixels. Todo SHALL calcularse en el dispositivo a partir de las Mood Entry. Los valores numéricos SHALL salir del nivel de la categoría del Mood (alto, medio, bajo; ADR 0003) y NUNCA de `intensity`. Ninguna tarjeta SHALL presentar una categoría como mejor que otra, y el nombre de cada categoría SHALL poder leerse siempre, sin depender del color.

#### Scenario: Usuario con entradas
- **WHEN** un usuario con entradas abre Insights
- **THEN** ve el resumen del mes, las rachas, la tendencia, el mood por día de la semana, las etiquetas y el ánimo y Year in Pixels, y cada categoría aparece con su nombre

#### Scenario: Usuario sin ninguna entrada
- **WHEN** un usuario sin entradas abre Insights
- **THEN** ve un estado vacío localizado que invita a registrar su primer día, sin gráficas ni cifras inventadas

### Requirement: Qué es gratis y qué es Premium
El resumen del mes, las rachas y la tendencia de 7 y 30 días SHALL estar disponibles sin suscripción. La tendencia de 90 y 365 días, el mood por día de la semana, las etiquetas y el ánimo y Year in Pixels SHALL requerir la suscripción. Quien no está suscrito SHALL ver esas tarjetas con una vista previa difuminada y la acción "Ver con Premium", que abre la hoja de suscripción con `source` = `insights`; la vista previa NO SHALL mostrar datos reales del usuario, y en la de etiquetas y ánimo NO SHALL aparecer ninguna etiqueta suya. Los suscriptores SHALL verlo todo sin avisos. Un usuario cuya suscripción vence SHALL conservar sus entradas y sus etiquetas y volver a ver los candados.

#### Scenario: Usuario gratis ve una tarjeta bloqueada
- **WHEN** un usuario sin suscripción abre Insights
- **THEN** el resumen, las rachas y la tendencia de 7 y 30 días se ven completos, y el mood por día de la semana, las etiquetas y el ánimo y Year in Pixels aparecen difuminados con "Ver con Premium"

#### Scenario: Elegir un rango Premium sin suscripción
- **WHEN** un usuario sin suscripción elige 90 o 365 días en la tendencia
- **THEN** se abre la hoja de suscripción y el rango activo sigue siendo el anterior

#### Scenario: Suscriptor
- **WHEN** un suscriptor abre Insights
- **THEN** todas las tarjetas se muestran con sus datos y ninguna lleva candado ni acción de suscripción

#### Scenario: Vista previa sin datos reales
- **WHEN** una tarjeta bloqueada se muestra difuminada
- **THEN** su contenido es una ilustración fija y no refleja las entradas ni las etiquetas del usuario

#### Scenario: Vista previa de etiquetas y ánimo
- **WHEN** un usuario sin suscripción tiene etiquetas propias y abre Insights
- **THEN** la tarjeta bloqueada de etiquetas y ánimo muestra una ilustración fija de barras, sin ningún nombre de etiqueta, ni suyo ni de ejemplo
