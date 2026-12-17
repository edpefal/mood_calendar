## Context

Ver `proposal.md`. Puntos que condicionan el orden: el CI solo corre `flutter analyze` y `flutter test` (no compila iOS ni Android); las pruebas locales ya pasan con 3.47.9; los builds locales de simulador y de debug de Android compilan, con avisos sobre `flutter_local_notifications` (sin Swift Package Manager) y sobre la versión de Kotlin (KGP).

## Goals / Non-Goals

**Goals:**
- La misma versión de Flutter en CI y en local, sin archivos que haya que revertir tras cada comando.
- Sin pines cuya única razón sea el Flutter del CI.

**Non-Goals:**
- Migrar a Swift Package Manager.
- Subir dependencias que no estén fijadas por este motivo.
- Funciones nuevas o rediseños.

## Decisions

**D1. Fijar 3.47.9, no "la última".** Es la versión ya usada en local, con las pruebas en verde. Si al implementar la local es otra, se usa la local y se anota.

**D2. Dos pasos separados.** Primero el CI y el proyecto en 3.47.9 con los pines intactos; después quitar pines, de uno en uno. Así un fallo se atribuye a Flutter o a una dependencia. Alternativa descartada: hacerlo todo junto.

**D3. Cada pin se decide por separado.** Los `dependency_overrides` se quitan. `fl_chart` y `file_picker` se suben solo si compilan y su función pasa en dispositivo; si no, se quedan fijados con el motivo nuevo escrito en `pubspec.yaml`. `file_selector` se vuelve a descartar salvo que se pruebe en un iPhone real.

**D4. Se prueba en dispositivos, no solo en CI.** El CI no ve fallos nativos: se compilan los releases con los scripts y se prueba en un iPhone, un Android y el Apple Watch reales.

**D5. Versión propia.** El cambio se publica en una versión sin funciones nuevas, para poder atribuir cualquier fallo.

## Risks / Trade-offs

- R8 o Gradle rompen el recordatorio de Android solo en release → probar el aviso y su toque con el `.aab` de la pista interna.
- El ciclo de vida de escenas de iOS o los plugins cambian el selector de archivos o el toque del recordatorio → probarlos en un iPhone real.
- El target del reloj deja de archivar → `scripts/build_ios_release.sh` y sus verificaciones antes de mergear.
- Las verificaciones de ID de publicidad fallan por SDK nuevos → no publicar hasta que pasen.
- `dart format` de la versión nueva reformatea muchos archivos → si ocurre, va en un commit aparte.

## Migration Plan

Rama propia y PR. Si algo no se puede resolver, se cierra el PR: `main` sigue en 3.32.1. Tras publicar, revertir es volver al commit anterior y sacar un build con número mayor.
