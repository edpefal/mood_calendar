## 1. Modelo y repositorio

- [ ] 1.1 Añadir `List<String>? tags` a `MoodEntry` y `HiveField(5)` opcional a `MoodModel` (sin migración); regenerar con `flutter pub run build_runner build`
- [ ] 1.2 Pasar `tags` por `saveMood`, `saveMoods` y el mapeo de entidad: conservarlas al cambiar el mood (a diferencia de `loggedAt`) y al guardar sin tocarlas
- [ ] 1.3 Tests del repositorio: ida y vuelta de `tags`, entrada anterior sin etiquetas, cambio de mood y guardado de nota que conservan las etiquetas

## 2. Reglas de dominio

- [ ] 2.1 Servicio puro de normalización del nombre (recortar y reducir espacios, comparar sin mayúsculas ni acentos conservando la primera forma, vacío no válido, tope de 20 caracteres)
- [ ] 2.2 Servicio puro de vocabulario: nombres en uso por entradas, uso por nombre, orden de la hoja (del día, por uso con desempate alfabético, sugerencias al final)
- [ ] 2.3 Política de topes (2 por día y 10 en total sin suscripción; 5 y 30 con Premium): agregar, crear un nombre nuevo, y quitar, renombrar y borrar siempre permitidos
- [ ] 2.4 Tests de las tres piezas, incluido el vocabulario por encima del tope tras importar o vencer la suscripción

## 3. Que ningún camino pierda las etiquetas

- [ ] 3.1 `ProcessWatchInboxUseCase`: conservar `existing?.tags` igual que la nota; el contrato del reloj no cambia
- [ ] 3.2 Revisar `MoodCubit` y el primer registro del onboarding para que no armen un `MoodEntry` sin `tags` (usar `copyWith`)
- [ ] 3.3 Test que recorre Log, cambio de mood, reloj, onboarding sobre un día existente e importación, y falla si alguno pierde las etiquetas

## 4. Textos y sugerencias

- [ ] 4.1 Getters en `AppStrings` (píldora, cuenta, título de la hoja, campo, sugerencias, Editar, renombrar, borrar, confirmaciones, fusión, marcador de bloqueo, cápsula del tope, motivo de desbloqueo) y la lista de diez sugerencias, en `app_strings_en.dart`, `_es`, `_de`, `_fr` e `_it` (los textos están en el apéndice de `design.md`)
- [ ] 4.2 Getter con función para "{n} días" con su singular en cada idioma, como `formatFullDate`
- [ ] 4.3 Test de que todas las subclases implementan los getters y de que ninguna sugerencia pasa de 20 caracteres

## 5. Hoja de etiquetas y Log

- [ ] 5.1 Estado de las etiquetas en el borrador del Log (se escriben solo al guardar; Edit abre el borrador con las de la entrada)
- [ ] 5.2 Píldora "Etiquetas" junto a la de nota, con cuenta; verificar a 390 pt y con texto grande (apilar si no cabe)
- [ ] 5.3 Hoja de etiquetas: chips seleccionables, campo "Nueva etiqueta", orden, sugerencias, área táctil de 44 pt y `Semantics`
- [ ] 5.4 Chips de solo lectura en la tarjeta Saved y en `DayDetailSheet`, que se acomodan en varias líneas; el calendario no cambia
- [ ] 5.5 Sin píldora de etiquetas en el primer registro del onboarding
- [ ] 5.6 Tests de widget: elegir sin mood no habilita Guardar, borrador intacto al cerrar sin guardar, chips en Saved y detalle, cuenta de la píldora

## 6. Topes y suscripción

- [ ] 6.1 Valor `tags` en `PremiumSource` y cápsula de contexto "Más etiquetas con Premium" en `showPremiumSheet`
- [ ] 6.2 Abrir la hoja al tocar el tope (etiqueta con el día lleno, nombre nuevo o sugerencia con el vocabulario lleno), sin tocar el borrador; las sugerencias siguen visibles
- [ ] 6.3 Tras comprar, volver a la hoja de etiquetas sin aplicar la etiqueta pendiente; nunca abrir la hoja a un suscriptor
- [ ] 6.4 Tests con `FakeMoodEntitlementsRepository`: ambos topes sin y con suscripción, reutilizar con el vocabulario lleno, vencimiento sin recorte

## 7. Renombrar y borrar

- [ ] 7.1 Casos de uso de renombrar (con fusión) y borrar: releer lo guardado justo antes de escribir y escribir en un solo lote con `saveMoods`
- [ ] 7.2 Modo "Editar" en la hoja con confirmaciones (fusión y borrar con el número de días), sin sujetarse a los topes
- [ ] 7.3 Refrescar con `fetchAll`/`refresh` sin cambiar de pestaña, pedir calificación ni mandar analíticas
- [ ] 7.4 Tests: renombrar, fusionar sin repetir en un día, borrar sin borrar entradas, cancelar, y escritura del reloj durante la operación

## 8. Bloqueo de notas

- [ ] 8.1 `TagChips` como único camino para mostrar etiquetas, con el marcador "Etiquetas bloqueadas" y sin cuenta bajo el bloqueo
- [ ] 8.2 Pedir autenticación al abrir la hoja y el modo Editar con la sesión bloqueada, una vez por sesión; la píldora dice solo "Etiquetas"
- [ ] 8.3 Test que falla si un archivo de presentación distinto de `TagChips` lee las etiquetas de una entrada (como el de `NoteText`)
- [ ] 8.4 Tests con `FakeNoteLockAuthenticator`: Saved y detalle ocultos, hoja que pide desbloquear, sesión desbloqueada sin pedirlo otra vez, sin código en el dispositivo

## 9. Exportación e importación

- [ ] 9.1 Exportador: `formatVersion` 3 y `tags` por entrada (lista vacía si no tiene), en el orden del día
- [ ] 9.2 Lector de importación: aceptar v1, v2 y v3, pedir actualizar desde la v4 y leer `tags` con tolerancia (ausente, nulo o mal formado deja la entrada sin etiquetas)
- [ ] 9.3 Planificador: normalizar los nombres, usar la forma del teléfono si coincide, completar las etiquetas solo si la entrada local no tiene y el mood coincide, sin recortar por los topes
- [ ] 9.4 Resumen de la importación con la cantidad de entradas que traen etiquetas, nunca nombres; asegurar que el `FormatException` no cita el archivo
- [ ] 9.5 Tests: ida y vuelta, v2 sin etiquetas, nombres con otra forma, más etiquetas que el tope, etiquetas mal formadas, completar etiquetas y segunda importación sin cambios

## 10. Analíticas y privacidad

- [ ] 10.1 `has_tags` en `analyticsParameterAllowlist` y en el evento de guardar; `tags` entre los valores de `source` de abrir la hoja
- [ ] 10.2 `tags` en `blockedContextKeys` (analíticas y Crashlytics)
- [ ] 10.3 Tests de `AnalyticsAppTelemetry`: `has_tags` sin nombres ni cantidad, `source` = `tags` y el parámetro fuera de la lista que se descarta

## 11. Verificación y documentación

- [ ] 11.1 `flutter analyze` y `flutter test` en verde; revertir `analysis_options.yaml` y `pubspec.lock` si el Flutter local 3.47 los reescribe
- [ ] 11.2 Probar en el simulador de iOS (390 pt, iPad, texto grande, modo oscuro): píldoras, hoja, chips, topes y modo Editar
- [ ] 11.3 Probar en un iPhone y un Apple Watch reales que elegir un mood desde el reloj conserva las etiquetas; probar el bloqueo con Face ID y en un Android real
- [ ] 11.4 Actualizar `CLAUDE.md` (sección de Log, bloqueo de notas, exportar e importar, analíticas, conteo de pruebas) y `backlog.md` (quitar la línea de etiquetas, anotar el filtro por etiqueta y `add-tag-insights`)
- [ ] 11.5 Subir la versión en un PR aparte, construir con los scripts de `scripts/` y subir a TestFlight y a la pista interna antes de publicar
- [ ] 11.6 Con la versión publicada, archivar el change con `/opsx:archive`
