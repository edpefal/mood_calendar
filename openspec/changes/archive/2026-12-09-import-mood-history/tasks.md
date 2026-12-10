## 1. Selector de archivos (comprobar primero)

- [x] 1.1 Añadir el selector de archivos con una versión compatible con Flutter 3.32.1 (design §7: `file_picker` 11.0.3; `file_selector` no abría el selector en iOS); verificar que `flutter analyze` y `flutter test` pasan en el CI y que iOS y Android compilan en debug
- [x] 1.2 Comprobar que el manifiesto de Android combinado no gana permisos y que iOS sigue compilando con deployment target 15.0

## 2. Export con hora de registro

- [x] 2.1 `formatVersion` 2 y `loggedAt` (hora local o nulo) en `JsonMoodHistoryExporter`, con sus tests

## 3. Lectura y reglas de combinación

- [x] 3.1 Lector del archivo: versiones 1 y 2, límite de 10 MB, errores tipados, entradas omitidas, fecha repetida y `loggedAt` ilegible; tests de cada escenario de validación
- [x] 3.2 Test de que un JSON mal formado con notas no deja texto del archivo en el logger ni en la telemetría
- [x] 3.3 Planificador puro (añadir, completar nota, conservar) con tests, incluido importar dos veces
- [x] 3.4 Escritura por lote en `MoodRepository` y `MoodRepositoryImpl`, actualizar los fakes de `test/` y probar con Hive que conserva `loggedAt` y las entradas existentes
- [x] 3.5 Caso de uso con `preview` y `apply` (recalcula al aplicar), con tests de cambio entre ambos y de fallo de escritura
- [x] 3.6 Test de ida y vuelta: exportar un historial e importarlo en un repositorio vacío da las mismas entradas

## 4. Interfaz

- [x] 4.1 Textos en `AppStrings` y en en, es, de, fr e it (fila, resumen, resultado, nada nuevo, archivo no válido, versión más nueva, error)
- [x] 4.2 Fila "Importar historial" en Settings con selector inyectable, estado de importando, diálogo de resumen y mensajes, con `Semantics`; borrar la copia temporal del archivo si el plugin la crea
- [x] 4.3 Tras aplicar con cambios, refrescar `MoodCubit` y `CalendarCubit` y publicar al reloj; cablear en `main.dart`, `tool/screenshots/main.dart` y `test/support/app_harness.dart`
- [x] 4.4 Tests de widget: cancelar selector, cancelar resumen, confirmar, nada nuevo, archivo no válido, bloqueo de notas activo sin autenticación, y sin pedido de calificación ni hoja de suscripción

## 5. Verificación en dispositivos

- [x] 5.1 Simulador de iOS (iPhone y iPad): flujo completo en claro y oscuro y con texto grande; el calendario, el Log e Insights se actualizan
- [x] 5.2 Android real: elegir el archivo desde Descargas, Drive y uno recibido por mensajería (design §7). **Descargas hecho (moto g30, Android 12, 2026-12-02)**: el selector abre y no filtra (un archivo sin extensión `.json` también se puede elegir); importar, reimportar, archivo ajeno, v1 y sin extensión funcionan; no queda copia del historial en la app (solo una carpeta vacía en `cache/file_picker`). **Drive hecho (2026-12-03)**: un export servido por Drive se lee, importa 45 entradas en una app sin datos y no deja copia. **Mensajería hecha** (probado por el usuario en el moto g30). **Build de release de la pista interna, 1.11.0 (52), con R8, Flutter 3.47.9 y Gradle 8.14 (2026-12-08)**: importar, reimportar y archivo ajeno funcionan; los tres planes cargan; el recordatorio llega (inexacto, unos 2 min tarde) y al tocarlo abre el Log; sin cierres ni errores de la app en el registro; exportar pide la autenticación del bloqueo de notas y, hecha, abre el panel de compartir (confirmado por el usuario)
- [x] 5.3 Pasar un archivo de iPhone a Android y de Android a iPhone e importarlo. **Hecho el lado Android**: exporta un v2 con `loggedAt` (45 de 45). **iPhone real con TestFlight 1.11.0 (52), probado por el usuario**: el selector abre y cancelar no hace nada; exportar e importar el mismo archivo responde que no hay nada nuevo; un export de Android se lee hasta el resumen (se canceló a propósito, sin importar) y la hoja Premium muestra los tres planes. **iPhone a Android hecho** (probado por el usuario en el moto g30): el export del iPhone se importó bien. En el sentido Android a iPhone no se confirmó la importación a propósito, para no mezclar datos de prueba con el historial real
- [x] 5.4 iPhone y Apple Watch reales: importar la entrada de hoy y ver que el reloj la muestra. **Hecho (2026-12-08, TestFlight 1.11.0 (52))**: el reloj mostró Calm tras importar (probado por el usuario)

## 6. Documentación y sitio

- [x] 6.1 Actualizar `CLAUDE.md`, `docs/risks.md` (la app ya importa su JSON) y `backlog.md`
- [x] 6.2 PR aparte para `site/privacy/`, `site/support/` y sus versiones `es/` (importación, hora de registro en el export y fecha de última actualización); mergearlo cuando la versión esté publicada. **Hecho (2026-12-09)**: PR #165 mergeado tras publicarse la 1.11.0 en las dos tiendas, y #166 corrigió la mención a la pestaña Tienda
