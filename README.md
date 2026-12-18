# Mood Calendar

Mood Calendar es una app Flutter para registrar el estado de ánimo de cada día, añadir una nota y revisar el mes en un calendario de colores. Los datos viven solo en el dispositivo. Está disponible en iOS y Android (mismo identificador, `com.artlab.moodcalendar`) y en cinco idiomas: inglés, español, alemán, francés e italiano.

- Sitio: <https://moodcalendar.app> (política de privacidad, términos y soporte)
- Versión actual: `1.13.0+59` (ver `pubspec.yaml`; la tarjeta "Etiquetas y ánimo" de Insights, aún sin publicar). La **1.12.0** (etiquetas por día) está publicada en las dos tiendas; la 1.11.0 (importar historial) y la 1.10.1 (rediseño completo, onboarding, bloqueo de notas e Insights) ya están publicadas, y antes salieron la 1.10.0 (suscripción Premium) y la 1.9.0 (Apple Watch). El estado al día está en `CLAUDE.md`.

## Qué hace

- **Registro diario** (pestaña Log): cuadrícula de moods agrupada por categoría (Positive, Peaceful, Neutral, Hard), una nota opcional por día y un estado "Saved" con la racha actual.
- **Etiquetas por día**: hasta 2 etiquetas por día (5 con Premium), con sugerencias, renombrar con fusión y borrar. Se guardan con el día, se ocultan con el bloqueo de notas y viajan en la exportación y la importación.
- **Catálogo de 19 moods**: 11 gratuitos y 8 premium. Los premium se desbloquean con una suscripción semanal, mensual o anual (3 días de prueba gratis solo en el anual, para clientes nuevos) que también abre los moods futuros; quien compró moods sueltos o Packs en versiones anteriores los conserva. Las compras pasan por RevenueCat (App Store y Google Play).
- **Calendario mensual** con celdas teñidas por categoría, selector de mes y año, y un resumen con el mood más frecuente, la distribución por categoría y las rachas. Tocar un día con entrada abre su detalle (mood, nota y la hora en que se registró).
- **Insights**: tendencia del ánimo (7, 30, 90 y 365 días), mood por día de la semana y Year in Pixels, calculados en el dispositivo. Gratis: resumen, rachas y tendencia de 7 y 30 días; el resto es Premium.
- **Recordatorio diario** local, con hora configurable y autoguardado.
- **Exportar e importar el historial** en JSON (con la hora de registro y las etiquetas): se comparte con la hoja del sistema y se puede traer a otro teléfono, también entre iPhone y Android. Lo que ya está en el teléfono nunca se reemplaza ni se borra.
- **Calificar la app** de forma automática (en hitos de uso) y manual desde Ajustes.
- **Apple Watch** (solo iOS): elegir el mood de hoy desde el reloj con un toque; el iPhone sigue siendo la única fuente de verdad.
- **Onboarding** de cuatro pasos en la primera ejecución (hora del recordatorio, permiso de notificaciones y primer registro) y **bloqueo de notas** Premium con Face ID, huella o el código del dispositivo.
- Cuatro pestañas en un bottom bar flotante: Calendar, Insights, Log y Settings. La oferta Premium es una hoja que se abre desde un mood bloqueado o desde Ajustes.
- Tema Sistema, Claro u Oscuro.
- Sistema visual de tinta `#1D1D22`, fondo de malla pastel y tarjetas de vidrio, con paleta clara y oscura definida una sola vez en `lib/core/theme/brand_colors.dart`.

El idioma sigue al del dispositivo (el inglés es el fallback).

## Privacidad

- No hay cuentas ni backend: las entradas (mood, nota, fecha) no salen del dispositivo.
- **Firebase Analytics** mide el uso de forma anónima (instalaciones activas, sesiones, versión y una lista cerrada de eventos), solo en builds de release. Se puede apagar en Ajustes → "Compartir datos de uso anónimos". No usa el ID de publicidad ni pide permiso de rastreo.
- **Firebase Crashlytics** reporta fallos de forma anónima, solo en release.
- **RevenueCat** gestiona la suscripción y las compras heredadas.

Los detalles están en la [política de privacidad](https://moodcalendar.app/privacy/) y, para quien mantiene el proyecto, en las secciones de privacidad de `CLAUDE.md`.

## Stack

- Flutter 3.x (el CI usa 3.32.1), Dart `>=3.6.0 <4.0.0`. iOS 15.0 como mínimo.
- Estado con `flutter_bloc` (Cubit); persistencia local con `hive`.
- Suscripción y compras con `purchases_flutter` (RevenueCat).
- App de Apple Watch en SwiftUI (`ios/WatchApp/`, WatchConnectivity), solo iOS.
- Firebase: `firebase_core`, `firebase_crashlytics` y `firebase_analytics`.
- Notificaciones locales con `flutter_local_notifications` y `timezone`.
- UI con `flutter_svg`, `google_fonts` (Poppins), `lottie` y `fl_chart` (gráficas de Insights).
- Bloqueo de notas con `local_auth` (versiones fijadas por el CI; ver `CLAUDE.md`).
- Plataforma: `in_app_review`, `url_launcher`, `package_info_plus`, `share_plus`, `path_provider` y `file_picker` (importar historial).
- Código generado con `freezed`, `json_serializable` y `hive_generator`.

## Arquitectura

Clean Architecture con ocho features (`mood`, `purchases`, `settings`, `watch`, `insights`, `onboarding`, `note_lock` y `tags`) y un `core/` compartido:

```text
lib/
  core/
    localization/   # AppStrings (abstracta) + una subclase por idioma
    logging/        # AppLogger (package:logger)
    navigation/     # MainShell: pestañas y bottom bar
    notifications/  # LocalNotificationService
    rating/         # Pedido de calificación (in_app_review)
    settings/       # Preferencias en Hive (recordatorio, datos de uso, calificación)
    telemetry/      # AppTelemetry; reporte de fallos (Crashlytics) y analíticas (Firebase)
    theme/          # Color de marca y superficies (brand_colors.dart)
    widgets/        # Widgets compartidos
  features/
    mood/           # data / domain / presentation: registro, calendario, resumen, exportación
    purchases/      # RevenueCat, entitlements y hoja de suscripción
    settings/       # Pantalla de Ajustes y su cubit
    insights/       # Pestaña Insights: servicios puros (tendencia, día de la semana, Year in Pixels) y tarjetas
    onboarding/     # Primera ejecución: 4 pasos y la decisión de cuándo mostrarlos
    note_lock/      # Bloqueo de notas con la autenticación del dispositivo
    tags/           # Etiquetas por día: reglas puras (normalización, vocabulario, tope) y la hoja de etiquetas
    watch/          # Apple Watch (solo iOS): canal de plataforma, casos de uso y coordinador
  main.dart
```

Reglas:

- La capa `presentation` no accede a Hive: pasa por cubits, casos de uso y repositorios.
- La persistencia de ajustes pasa por `AppSettingsRepository` (`core/settings/`).
- Logging y telemetría van por abstracciones (`AppLogger`, `AppTelemetry`), nunca por los paquetes directos.
- La telemetría se compone en `main.dart` como Logger → Crashlytics → Analytics. `AnalyticsAppTelemetry` solo reenvía una lista cerrada de eventos y parámetros, sin datos de las entradas.
- Todo control interactivo lleva `Semantics`.

El resto de carpetas del repo:

| Carpeta | Contenido |
|---|---|
| `scripts/` | Builds de release de iOS y Android y sus verificaciones |
| `ios/WatchApp/` | App de Apple Watch (SwiftUI); el puente del iPhone está en `ios/Runner/Watch/` |
| `tool/watch/` | Scripts del target del reloj y de sus íconos |
| `site/` | Sitio web estático de `moodcalendar.app` (Vercel) |
| `aso/` | Material de las fichas de las tiendas |
| `tool/screenshots/` | Generadores de capturas y arte de App Store y Google Play |
| `openspec/` | Specs vigentes (`specs/`) e historial de cambios (`changes/archive/`) |
| `docs/` | ADRs, riesgos aceptados y notas históricas |

## Puesta en marcha

```sh
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs   # solo si cambias modelos freezed/json/hive
flutter run
```

Los archivos generados (`*.g.dart`, `*.freezed.dart`) se versionan.

Sin la llave de RevenueCat la app arranca igual, pero todas las compras fallan con "producto no disponible". Para probar la tienda con el catálogo real:

```sh
flutter run --dart-define=REVENUECAT_IOS_API_KEY=<key appl_...>        # iOS
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=<key goog_...>    # Android
```

Firebase (Crashlytics y Analytics) solo se activa en builds de release; en debug, en los tests y en el entrypoint de capturas no sale nada del dispositivo.

## Comandos de desarrollo

```sh
flutter analyze        # lint; debe estar limpio para hacer merge
flutter test           # suite completa
dart format lib test   # formato
```

## Builds de release

Los builds de las tiendas **solo** se generan con los scripts de `scripts/`; no se corre `flutter build ipa` ni `flutter build appbundle` a mano (un hook de Claude Code lo bloquea en sesiones del agente):

```sh
REVENUECAT_IOS_API_KEY=<key> STORE_VERIFIED=1 scripts/build_ios_release.sh
REVENUECAT_ANDROID_API_KEY=<key> STORE_VERIFIED=1 scripts/build_android_release.sh
```

Los scripts exigen la llave de RevenueCat, la pasan con `--dart-define` y comprueban que quedó dentro del binario, que Crashlytics tiene su configuración y que el build no enlaza el ID de publicidad. El detalle (qué significan `STORE_VERIFIED` e `INTERNAL_TEST_BUILD`, cómo se sube cada build y qué se hace en App Store Connect y Play Console) está en `CLAUDE.md`, secciones "Build de release" y "Flujo de release".

## Pruebas y CI

Hay 602 pruebas unitarias y de widget en 54 archivos de `test/`: repositorios, catálogo, categorías y resolver, resumen y rachas, Insights, onboarding, bloqueo de notas, calificación, exportación, cubits de moods, compras y ajustes, pantallas principales, el manifiesto de Android, el contraste del color de marca y la telemetría (analíticas y reporte de fallos). Los fakes viven en `test/support/`. La lógica de Swift (buzón del iPhone y modelo del reloj) se prueba con XCTest en `ios/RunnerTests/`. Para compilar `Runner` en simulador hace falta el runtime de watchOS (`xcodebuild -downloadPlatform watchOS`).

`.github/workflows/ci.yml` corre `flutter pub get`, `flutter analyze` y `flutter test` en cada push a `main`, en cada pull request y a mano. El repo protege `main`: los PR necesitan que pase el check "Analyze and Test".

## Flujo de trabajo

- Siempre en ramas y con PR; nada de push directo a `main`. Se borra la rama una vez mergeada.
- Commits con [Conventional Commits](https://www.conventionalcommits.org/) (`feat(settings): ...`, `fix(mood): ...`, `docs(openspec): ...`).
- Los cambios no triviales siguen el flujo de OpenSpec (proponer, implementar, archivar); los specs vigentes están en `openspec/specs/`.

## Documentación

- `CLAUDE.md` — guía de trabajo del proyecto: estado actual, reglas de arquitectura, compras, releases, privacidad y sitio web.
- `CONTEXT.md` — glosario del dominio (Mood vs Mood Entry, Tier, Unlocked, Subscription, Intensity...).
- `PRODUCT.md` y `DESIGN.md` — contexto de producto y sistema visual del sitio y la marca.
- `docs/watch-sync-contract.md` y `docs/watch-testing.md` — sincronización y pruebas del Apple Watch.
- `openspec/specs/` — comportamiento vigente de cada área; `openspec/changes/archive/` — el historial.
- `docs/adr/` — decisiones de arquitectura; `docs/risks.md` — riesgos aceptados de las compras.
- `backlog.md` — trabajo pendiente.
