# WhichBetter

App Android (Flutter) para comparar dos productos de supermercado y decidir cuál conviene más. Escaneás el código de barras (datos de Open Food Facts) o fotografiás la tabla nutricional, ingresás el precio en ARS y un modelo de IA que **vos configurás** (OpenAI, Anthropic, Gemini o compatible con OpenAI, con tu propia API key) devuelve la comparación. No hay backend propio ni telemetría; el historial se guarda solo en tu dispositivo.

## Requisitos

- Flutter 3.50 (Dart incluido) y Android SDK (compileSdk 37), JDK 17.
- Dispositivo o emulador con Android 10 (API 29) o superior.
- Una API key de algún proveedor de IA soportado (se pide dentro de la app).

## Cómo correr

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # genera código de drift
flutter run
```

## Tests y análisis

```bash
flutter analyze
flutter test
```

## Estructura principal

- `lib/ai/`: proveedores de IA (OpenAI, Anthropic, Gemini) y soporte de visión.
- `lib/app/`: router y rutas.
- `lib/data/`: base de datos local (drift) y cliente de Open Food Facts.
- `lib/features/compare/`: flujo de comparación, escáner, foto de tabla, resultado.
- `lib/features/history/`: historial local.
- `lib/features/settings/`, `lib/features/profile/`: configuración del proveedor y perfil.
- `test/`: tests unitarios y de widgets.
- `android/`: proyecto Android (firma de release vía `android/key.properties`).

## Documentación

- [Guía de publicación en Google Play](docs/publicacion.md)
- [Política de privacidad (borrador)](docs/politica-de-privacidad.md)
- [Ficha de Play Store](docs/ficha-play-store.md)
