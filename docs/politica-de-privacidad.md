# Política de privacidad de WhichBetter

> **BORRADOR.** Este texto describe el comportamiento técnico de la app y no constituye asesoramiento legal. Antes de publicarlo, revisalo (idealmente con un profesional), completá los datos de contacto y alojalo en una URL pública para la ficha de Google Play.

Última actualización: <fecha>

WhichBetter ("la app") es una aplicación Android que compara dos productos de supermercado. Esta política explica qué datos usa la app, a quién se envían y cómo controlarlos.

## 1. Quién es responsable

Responsable: <nombre del desarrollador>. Contacto: <email de contacto>.

La app **no tiene servidor propio, ni cuentas de usuario, ni publicidad, ni analíticas o telemetría propias**. No recopilamos ni recibimos tus datos.

## 2. Qué datos maneja la app

| Dato | Para qué | Dónde queda | A quién se envía |
|---|---|---|---|
| API key del proveedor de IA que configurás | Autenticarte ante tu proveedor | Cifrada en tu dispositivo (Android Keystore / almacenamiento seguro) | Solo al proveedor de IA que elegiste, en cada consulta |
| Datos de los productos (nombre, valores nutricionales, precio en ARS) y el perfil/preferencias que ingreses | Generar la comparación | Local (base de datos del dispositivo) | Al proveedor de IA que elegiste, dentro de la consulta |
| Código de barras escaneado | Buscar el producto | No se guarda aparte del historial | Solo el número del código a Open Food Facts |
| Foto de la tabla nutricional | Extraer los valores nutricionales | Archivo temporal; se borra tras el análisis | Solo al proveedor de IA que elegiste |
| Historial de comparaciones | Que puedas revisarlo | Local (SQLite en tu dispositivo) | A nadie |

## 3. Cámara

La app solicita el permiso de cámara únicamente para escanear códigos de barras y para fotografiar tablas nutricionales. Las imágenes del escáner se procesan en el dispositivo. Podés revocar el permiso en los ajustes de Android; podrás seguir cargando datos a mano.

## 4. Servicios de terceros

Los datos salen del dispositivo solo hacia estos servicios, en las situaciones descritas:

- **Proveedor de IA que vos elegís** (OpenAI, Anthropic, Google Gemini u otro compatible con la API de OpenAI): recibe los datos de los productos, el perfil y, si usás la función de foto, la imagen de la tabla, junto con tu API key. Su tratamiento de los datos se rige por sus propios términos y políticas de privacidad, y el uso de la API puede tener un costo que te cobra ese proveedor. Revisá sus políticas antes de usarlos.
- **Open Food Facts** (openfoodfacts.org): recibe únicamente el número del código de barras escaneado.

La app no envía tu identidad, ubicación ni identificadores publicitarios a ningún servicio.

## 5. Conservación y borrado

- Todo se guarda localmente. No tenemos copia de tus datos.
- Podés borrar comparaciones del historial desde la app, quitar o cambiar tu API key en Configuración, o borrar todos los datos desde Ajustes de Android > Apps > WhichBetter > Almacenamiento > Borrar datos, o desinstalando la app.
- Los datos que ya hayas enviado a un proveedor de IA u Open Food Facts se rigen por las políticas de esos servicios; para solicitar su borrado contactá directamente con ellos.

## 6. Seguridad

La API key se almacena con el almacenamiento seguro de Android (Keystore) y no se registra en logs. Las comunicaciones con los servicios usan HTTPS. Ningún sistema es infalible.

## 7. Menores

La app está dirigida a personas adultas y no está pensada para menores de edad.

## 8. Información orientativa

Los resultados los genera una IA y pueden contener errores. **No es consejo médico ni nutricional.**

## 9. Cambios y contacto

Si esta política cambia, se actualizará la fecha y se publicará la nueva versión en esta misma URL. Consultas o pedidos sobre tus datos: <email de contacto>.
