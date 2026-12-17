## Why

El CI construye y prueba con Flutter 3.32.1 (Dart 3.8) y la máquina de desarrollo ya usa 3.47.9. Esa diferencia obliga a fijar dependencias (`local_auth_*`, `flutter_plugin_android_lifecycle`, `fl_chart`, `file_picker`), a revertir a mano los archivos que reescribe el Flutter local (`analysis_options.yaml`, `pubspec.lock`) y hace que lo que se publica no se haya probado en CI con la misma versión.

## What Changes

- El CI pasa a Flutter 3.47.9, la misma versión que la máquina de desarrollo.
- Se quitan los `dependency_overrides` y se revisan los pines de `fl_chart` y `file_picker`.
- Se versionan los cambios que Flutter 3.47 hace en `analysis_options.yaml`, `pubspec.lock` y los proyectos nativos.
- Se ajustan la configuración de Android e iOS que la nueva versión exija.
- Se actualiza la documentación que menciona 3.32.1 y sus limitaciones.

Sin cambios de comportamiento para el usuario.

Se implementa **después de publicar la 1.12.0** en las dos tiendas: si Apple la rechaza, hay que poder corregirla con las herramientas con las que se construyó.

## Capabilities

### New Capabilities
Ninguna.

### Modified Capabilities
Ninguna (`skip_specs: true`: es un cambio de herramientas).

## Impact

- `.github/workflows/ci.yml`, `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `android/`, `ios/` (incluido el target del reloj) y `CLAUDE.md`.
- Las dependencias fijadas pueden subir de versión: bloqueo de notas, gráficas de Insights y selector de archivos necesitan probarse de nuevo.
- Los scripts de release y sus verificaciones (`scripts/`) deben seguir pasando.
- No cambia qué datos recoge la app, así que las declaraciones de las tiendas no cambian, salvo que un SDK actualizado diga otra cosa.
