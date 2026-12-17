## 1. Preparación

- [ ] 1.1 Confirmar que la 1.12.0 está publicada en App Store y Google Play y que no hay ramas sin mergear que choquen
- [ ] 1.2 Crear la rama desde `main` y anotar la versión local de Flutter (`flutter --version`, canal incluido)

## 2. CI y proyecto en la versión nueva, con los pines intactos

- [ ] 2.1 `FLUTTER_VERSION` a 3.47.9 en `.github/workflows/ci.yml`
- [ ] 2.2 `flutter pub get` y versionar `pubspec.lock`, `analysis_options.yaml` y los cambios nativos, revisando cada diff
- [ ] 2.3 `flutter analyze` y `flutter test` en verde en local y en CI
- [ ] 2.4 Compilar iOS y Android y resolver los errores; revisar el aviso de Kotlin (KGP)

## 3. Dependencias fijadas

- [ ] 3.1 Quitar los `dependency_overrides` y comprobar resolución, pruebas y compilación
- [ ] 3.2 Probar subir `fl_chart` y revisar las gráficas de Insights
- [ ] 3.3 Probar subir `file_picker` y comprobar que sigue sin APIs de fotos ni audio
- [ ] 3.4 Dejar en `pubspec.yaml` el motivo de los pines que se queden

## 4. Verificación

- [ ] 4.1 Builds de release con los scripts de `scripts/`, con todas sus verificaciones
- [ ] 4.2 iPhone real: bloqueo de notas, importar y exportar historial, compra de prueba, recordatorio y su toque
- [ ] 4.3 Android real: lo mismo, con el build de la pista interna
- [ ] 4.4 Apple Watch: elegir el mood y ver que llega al iPhone

## 5. Cierre

- [ ] 5.1 Actualizar `CLAUDE.md` (versiones, pines y la nota de revertir archivos)
- [ ] 5.2 Subir la versión, publicar en las dos tiendas y archivar el change
