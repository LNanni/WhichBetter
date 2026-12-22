# Ficha de Play Store (borrador)

Los límites de Google Play (verificalos en Play Console, pueden cambiar): título 30, descripción breve 80, descripción completa 4000 caracteres.

## Título (máx. 30)

```
WhichBetter: ¿cuál conviene?
```

## Descripción breve (máx. 80)

```
Compará dos productos del súper con IA: escaneá, ingresá el precio y decidí.
```

## Descripción completa (máx. 4000)

```
WhichBetter te ayuda a decidir cuál de dos productos del supermercado conviene más, mirando precio y composición nutricional.

CÓMO FUNCIONA
1. Cargá el producto A y el producto B: escaneá el código de barras o fotografiá la tabla nutricional.
2. Ingresá el precio de cada uno en pesos argentinos (ARS).
3. Recibí una comparación clara: qué conviene, por qué y qué diferencias importan.

PENSADO PARA COMPRAR EN ARGENTINA
- Precios en pesos argentinos.
- Escáner de códigos de barras (EAN) con datos de la base abierta Open Food Facts.
- Si el producto no está en la base, podés fotografiar la tabla nutricional o cargar los datos a mano.

TU IA, TUS REGLAS
WhichBetter no tiene servidor propio ni cuentas. Vos elegís el proveedor de inteligencia artificial y usás tu propia API key:
- OpenAI
- Anthropic (Claude)
- Google Gemini
- Cualquier servicio compatible con la API de OpenAI

Tu API key se guarda cifrada en tu dispositivo (Android Keystore) y se usa únicamente para hablar con el proveedor que elegiste. El uso de la API puede tener un costo que te cobra tu proveedor; la app te lo avisa antes de empezar.

PRIVACIDAD
- Sin cuentas, sin publicidad y sin analíticas ni telemetría propias.
- Al escanear un código de barras solo se envía el número del código a Open Food Facts.
- Las fotos de la tabla nutricional se envían únicamente al proveedor de IA que configuraste y se borran del dispositivo después del análisis.
- El historial de comparaciones queda guardado solo en tu teléfono y podés borrarlo cuando quieras.

HISTORIAL
Volvé a ver tus comparaciones anteriores, incluso sin conexión.

IMPORTANTE
WhichBetter ofrece información orientativa generada por inteligencia artificial, que puede contener errores. No es consejo médico ni nutricional. Ante una dieta especial, alergia o condición de salud, consultá a un profesional.

La app es independiente: no está afiliada a Open Food Facts ni a ningún proveedor de IA.

Requiere Android 10 o superior y conexión a internet para comparar.
```

## Categoría sugerida

Compras (Shopping). Alternativa: Comida y bebida (Food & Drink) o Salud y bienestar. Verificar las opciones vigentes en Play Console; "Compras" es la más coherente con el uso (decidir una compra).

## Etiquetas sugeridas

Compras, supermercado, comparador, código de barras, información nutricional.

## Capturas sugeridas (teléfono, mín. 2, ideal 4 a 8)

1. Pantalla principal de comparación con dos productos cargados.
2. Escáner de código de barras apuntando a un producto.
3. Foto de la tabla nutricional y datos extraídos para revisar.
4. Resultado de la comparación con el aviso "No es consejo médico".
5. Historial de comparaciones.
6. Configuración del proveedor de IA (sin mostrar ninguna API key real).

Además: ícono de 512x512 px (PNG de 32 bits, derivado del ícono vectorial) y gráfico de funciones de 1024x500 px. Las capturas no deben incluir keys ni datos personales.
