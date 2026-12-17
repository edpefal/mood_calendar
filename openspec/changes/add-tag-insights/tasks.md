## 1. Servicio de dominio

- [x] 1.1 Añadir a `InsightsThresholds` el rango (90 días), el mínimo de días con y sin etiqueta (4), el mínimo de entradas del rango (14) y el tope de etiquetas mostradas (5)
- [x] 1.2 `TagMoodBreakdown.compute(entries, today)`: por etiqueta, días con ella y reparto por categoría de esos días frente al de los días sin ella en los últimos 90 días; omite las etiquetas que no llegan a los mínimos; ordena por días con la etiqueta y alfabético en empate; máximo 5
- [x] 1.3 Tests del servicio: reparto con y sin, orden y tope, etiqueta que casi siempre está, rango de 90 días (borde incluido y excluido), entradas sin categoría reconocible, sin etiquetas, y que sale del nivel de la categoría y nunca de `intensity`

## 2. Textos

- [x] 2.1 Getters en `AppStrings` y sus 5 subclases: título de la tarjeta, "{etiqueta} · {n} días" (con singular), "con" y "sin", descripción accesible por etiqueta, estado de datos insuficientes con la invitación a etiquetar y la descripción accesible con el bloqueo activo
- [x] 2.2 Test de que todas las subclases implementan los getters y de que ningún texto afirma causalidad

## 3. Tarjeta

- [x] 3.1 `TagMoodCard`: por etiqueta, nombre y días, dos barras apiladas de cuatro segmentos (con y sin) con porcentajes, leyenda con el nombre de las cuatro categorías (`CategoryLegend`) y `Semantics` por etiqueta
- [x] 3.2 Estado de datos insuficientes (`NotEnoughData`) con la invitación a etiquetar más días
- [x] 3.3 Con el bloqueo de notas activo y bloqueado: marcador de etiquetas bloqueadas y acción de desbloquear; sin nombres ni número de días en pantalla ni en la descripción accesible; desbloquear muestra los datos
- [x] 3.4 Vista previa fija de barras sin ningún nombre de etiqueta para `LockedInsightCard`, junto a `SampleBarsPreview` y `SamplePixelsPreview`
- [x] 3.5 Cablear la tarjeta en `InsightsScreen` entre el mood por día de la semana y Year in Pixels: Premium con datos, gratis con `LockedInsightCard` y "Ver con Premium" con `source` = `insights`

## 4. Pruebas de pantalla

- [x] 4.1 Suscriptor con datos suficientes: se ve la tarjeta con repartos y nombres de categoría
- [x] 4.2 Datos insuficientes: pocas entradas, ninguna etiqueta con 4 días con y 4 sin, y sin etiquetas
- [x] 4.3 Sin suscripción: tarjeta difuminada con "Ver con Premium", ninguna etiqueta suya en pantalla y la hoja se abre con `source` = `insights`
- [x] 4.4 Con `FakeNoteLockAuthenticator`: bloqueado oculta nombres y días, desbloquear los muestra, y la descripción accesible no nombra etiquetas
- [x] 4.5 Test que falla si otro archivo de presentación de Insights lee `.tags`
- [x] 4.6 Texto grande (200 %) y los dos modos de color sin desbordes ni recortes

## 5. Cierre

- [ ] 5.1 `flutter analyze` y `flutter test` en verde; revertir `analysis_options.yaml` y `pubspec.lock` si el Flutter local 3.47 los reescribe
- [x] 5.2 Probar en el simulador de iOS y en un Android real con datos de varias semanas y etiquetas, con y sin suscripción y con el bloqueo activo (2026-12-17: simulador iPhone 16e y moto g30 con Android 12, con huella real)
- [x] 5.3 Actualizar `CLAUDE.md` (sección de Insights y etiquetas, conteo de pruebas) y `backlog.md`
- [ ] 5.4 Subir la versión en un PR aparte, construir con los scripts de `scripts/` y subir a TestFlight y a la pista interna antes de publicar
- [ ] 5.5 Con la versión publicada, archivar el change con `/opsx:archive`
