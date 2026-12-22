# Guía de publicación en Google Play

Pasos a cargo del desarrollador (cuentas, claves y aceptación de términos los hacés vos). Los montos, plazos y requisitos de Google cambian: **verificá cada punto marcado con (verificar) en la documentación vigente de Play Console**.

## 1. Crear la keystore de subida

```bash
keytool -genkey -v -keystore ~/whichbetter-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

> **Advertencia:** guardá la keystore y sus contraseñas con **backup** (gestor de contraseñas y copia fuera de la PC). **Nunca** las subas al repositorio. Con Play App Signing, si perdés la clave de subida se puede restablecer vía soporte de Google, pero es un trámite; igual cuidala.

## 2. Configurar la firma

```bash
cp android/key.properties.example android/key.properties
```

Editá `android/key.properties` con tus contraseñas, `keyAlias=upload` y `storeFile` apuntando a la `.jks`. Ese archivo y `*.jks`/`*.keystore` están en `android/.gitignore`. Sin `key.properties`, el build release usa la firma debug (sirve para probar localmente, **no** para subir a Play).

## 3. Versión y build

1. En `pubspec.yaml`, `version: 1.0.0+1`: el número tras `+` es el `versionCode` y **debe aumentar en cada subida** a Play.
2. Verificar:
   ```bash
   flutter analyze && flutter test
   flutter build appbundle --release
   ```
3. El bundle queda en `build/app/outputs/bundle/release/app-release.aab`.

## 4. Cuenta de desarrollador de Google Play

- Crear la cuenta en Play Console. Pago único de registro, aprox. USD 25 (verificar).
- Verificación de identidad y, según el tipo de cuenta, datos de contacto/teléfono (verificar).
- Cuentas personales nuevas: Google exige una **prueba cerrada con un mínimo de testers durante un período determinado** antes de poder pedir acceso a producción (hoy se menciona 12 testers durante 14 días; verificar la política vigente).

## 5. Crear la app

Play Console > Crear app: nombre, idioma predeterminado (español, Argentina), tipo Aplicación, gratuita o de pago, aceptar declaraciones. El nombre de paquete será `com.whichbetter.which_better` y **no se puede cambiar** después.

## 6. Play App Signing

Al subir el primer bundle, aceptá Play App Signing (recomendado): Google guarda la clave de firma final y vos firmás con la clave de subida (`upload`).

## 7. Pistas de prueba

1. **Prueba interna**: hasta 100 testers por email, disponible en minutos. Subí el `.aab` acá primero.
2. **Prueba cerrada**: para cuentas personales nuevas, reclutá los testers requeridos y mantené la prueba el tiempo exigido (ver punto 4).
3. Después, solicitá acceso a producción y publicá.

## 8. Ficha de la tienda

Usá los textos de [ficha-play-store.md](ficha-play-store.md): título, descripciones, categoría, ícono 512x512, gráfico de funciones 1024x500 y capturas.

## 9. Política de privacidad

Completá `<email de contacto>`, fecha y responsable en [politica-de-privacidad.md](politica-de-privacidad.md), publicalo en una URL pública (por ejemplo GitHub Pages o un sitio propio) y cargá esa URL en Play Console > Contenido de la app > Política de privacidad.

## 10. Contenido de la app

- **Clasificación de contenido**: cuestionario IARC. Sugerido: sin violencia, sexo, drogas, juegos de azar ni contenido generado por usuarios visible a otros. La IA genera texto de comparación: si el cuestionario consulta por contenido generado por IA, respondé con honestidad (verificar).
- **Público objetivo**: solo adultos (18+); no dirigida a niños. Evita así los requisitos de Familias.
- **Anuncios**: no contiene anuncios.
- **Declaración de permisos**: la app usa `CAMERA` (escanear códigos de barras y fotografiar tablas nutricionales) e `INTERNET`. La cámara está declarada como no obligatoria (`required=false`). No usa permisos de SMS, ubicación, contactos ni almacenamiento amplio.
- **Aplicaciones de salud/finanzas**: la app no es de salud ni dispositivo médico; incluye el aviso "No es consejo médico". Si Play Console muestra la declaración de apps de salud, revisá si aplica (verificar).

### Formulario de Seguridad de los datos (respuestas sugeridas, verificalas)

Basadas en el comportamiento actual: no hay servidor propio ni SDK de analíticas; los datos van al proveedor de IA elegido por el usuario y a Open Food Facts.

| Pregunta | Respuesta sugerida |
|---|---|
| ¿Recopila o comparte datos del usuario? | Sí (los datos se transmiten fuera del dispositivo a terceros elegidos por el usuario). Alternativa que debés evaluar: Google distingue "transferencia a un tercero a pedido del usuario"; verificá si tu caso encaja en la excepción de "no compartido" |
| ¿Datos cifrados en tránsito? | Sí (HTTPS) |
| ¿Puede el usuario pedir que se borren los datos? | Sí: los datos son locales; se borran desde la app o al desinstalar |
| Fotos | Se transmiten al proveedor de IA elegido (para extraer la tabla nutricional); no son opcionales para esa función pero la función es opcional; no se guardan |
| Información de la app (otro contenido: nombres/precios de productos) | Transmitido al proveedor de IA elegido; función principal de la app |
| Credenciales (API key del usuario) | Se transmite al proveedor de IA elegido para autenticar; guardada cifrada localmente |
| Ubicación, contactos, datos financieros, identificadores, historial de navegación, salud | No se recopilan |
| Analíticas / publicidad / seguridad de la cuenta | No |

Marcá el propósito como "Funcionalidad de la app". Revisá con el formulario real: las categorías y la definición de "compartir" las fija Google.

## 11. Checklist de pruebas en dispositivos reales (Definición de hecho)

Usar un build release firmado instalado desde la pista interna o `flutter install --release`.

- [ ] **OpenAI** con API key real: comparación completa OK.
- [ ] **Anthropic** con API key real: comparación completa OK.
- [ ] **Gemini** con API key real: comparación completa OK.
- [ ] (Opcional) endpoint compatible con OpenAI.
- [ ] **Extracción por foto** con un modelo con visión de cada proveedor (OpenAI, Anthropic, Gemini): los valores de la tabla se extraen y se pueden revisar/editar.
- [ ] La foto se borra tras el análisis (no queda en cache/almacenamiento).
- [ ] **Escáner** con códigos de barras reales argentinos (EAN-13 que empiezan con 779): producto encontrado en Open Food Facts y producto no encontrado (cae a carga manual/foto).
- [ ] Permiso de cámara: aceptar, denegar y denegar permanentemente; la app se comporta bien.
- [ ] **Historial offline**: con modo avión se ven y abren las comparaciones guardadas; sin red, la comparación nueva muestra un error claro.
- [ ] **La API key no se ve en logs**: `adb logcat` durante guardar la key y hacer consultas, buscar la key (`adb logcat | grep -i "<primeros caracteres de la key>"`) sin resultados.
- [ ] La key no aparece en pantalla completa tras guardarla (enmascarada).
- [ ] El build release tiene red (permiso `INTERNET` presente) y no crashea con minify/R8 activos.
- [ ] El texto "No es consejo médico" se ve en los resultados.
- [ ] Ícono y nombre "WhichBetter" correctos en el launcher (incluido ícono adaptable/temático).

## 12. Subida y publicación

Subí el `.aab` a la pista interna, luego cerrada, completá todas las secciones de "Contenido de la app" y la ficha, enviá a revisión y, tras la prueba cerrada requerida, solicitá producción.
