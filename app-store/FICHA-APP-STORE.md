# Ficha de App Store Connect: Scorely para iPhone

App: **Scorely** · bundle `bet.scorely.app` (+ widget `bet.scorely.app.widget`) · versión 1.2.0 (build = número de run de TestFlight) · solo iPhone · iOS 15 o superior · gratis.
Preparada el 11-oct-2026 con la ficha de Google Play (`android/PLAY-STORE.md`), la web en vivo (scorely.tv, /privacidad/, /en-gb/privacy/, /sobre-scorely/) y las normas de Apple vigentes.

Los textos están listos para subirse solos con `fastlane deliver` desde `fastlane/metadata/`. Si cambias un texto, edítalo en `generar_metadata.py` y vuelve a correrlo: el script reescribe los ficheros y comprueba los límites.

## Actualización 9-nov-2026 (v1.2.0): lista para enviar en cuanto exista la cuenta

- **Funciones nativas para la norma 4.2, en el build:** avisos de gol por APNs (permiso nativo, token enviado a scorely.tv con la sesión del usuario mediante /api/push/subscribe, tocar el aviso abre el partido), widget WidgetKit «Tus partidos de hoy» (pequeño, mediano y grande; también en Ajustes > Widget), Universal Links `applinks:scorely.tv`, App Group `group.bet.scorely.app`. Capturas nuevas en el artefacto de CI: `<edición>-widget.png` y `es-mx-avisos.png` (diálogo de permiso del sistema).
- **Hecho desde el 11-oct:** «Borrar cuenta» en vivo (12-oct, Mi cuenta), GA4 sin uso publicitario en la app (Tracking = No), solo iPhone, capturas 6,9".
- **Servidor (rama `feat/app-tiendas-push`, sin publicar):** envío a APNs con la clave .p8 (variables `APNS_KEY_ID`, `APNS_TEAM_ID`, `APNS_P8_PATH`), `apple-app-site-association` con `APPLE_TEAM_ID` y `/api/app/hoy` para el widget. Hasta publicarla, el widget sale vacío y los avisos de iPhone no llegan.
- **App Privacy, cambio por los avisos:** «Identificadores → ID de dispositivo» pasa a usarse también para **Funcionalidad de la app** (el token de avisos va vinculado a la cuenta). Sigue sin seguimiento.
- **Sigue pendiente de Jose:** cuenta Apple Developer, clave de API (4 secretos), clave APNs .p8, crear la app en App Store Connect, cuenta demo para el revisor y nombre + teléfono de contacto (`review_information/`).

## 0. Lo que hay que resolver ANTES de enviar a revisión

| # | Pendiente | Por qué |
|---|---|---|
| 1 | **Borrar la cuenta desde dentro de la app.** Hoy NO existe: la web solo dice «escribe a contact@scorely.tv» (comprobado en /privacidad/, en /es-pe/cuenta/ y en `app.js` el 11-oct). | La norma 5.1.1(v) obliga a toda app que permite crear una cuenta a ofrecer el borrado dentro de la app. Las notas para el revisor ya dicen «Account > Delete account»: hay que construirlo con ese nombre, o cambiar la nota. Es la causa de rechazo más probable. |
| 2 | **Cuenta demo** para el revisor. `~/.credentials/scorely-app-review.txt` aún no existe. | Sin cuenta demo Apple rechaza las apps con login (norma 2.1). Cuando exista el fichero, se vuelve a correr `generar_metadata.py` y rellena `demo_user.txt`. La contraseña se pasa al subir y no se guarda en el repo. |
| 3 | **Nombre, apellido y teléfono de contacto** para el revisor (`review_information/`). | Apple los pide. Puse el correo `contact@scorely.tv` (es el único contacto público de la web). Falta confirmar que alguien lo lee. |
| 4 | ~~GA4 dentro de la app sin uso publicitario~~ **HECHO en la app (11-oct)** | La app fija, antes de que cargue GTM, el consentimiento `ad_storage`/`ad_user_data`/`ad_personalization` = denied y `allow_google_signals=false`. Respuesta App Privacy: **Seguimiento = No**, sin ATT. |
| 5 | ~~`TARGETED_DEVICE_FAMILY`~~ **HECHO (11-oct): solo iPhone (`"1"`)** | No hacen falta capturas de iPad. |
| 6 | **Política de privacidad** dice «la app Scorely para Android». | Tiene que nombrar también la app de iPhone y no hablar de «Chrome a pantalla completa». No hay versión en portugués: /pt-br/privacidade/ da 404, así que pt-BR apunta a la española. |
| 7 | **Capturas** de iPhone 6,9" (1320×2868) | Las saca solas la compilación de GitHub (`ci/capturas.sh`, artefacto `scorely-ios` > `capturas/`): selector + 4 pestañas × es-MX, pt-BR, en-US. Elegir las que no muestren cuotas. |

## 1. Datos generales

| Campo | Valor |
|---|---|
| Nombre en la tienda | es: «Scorely: Resultados en vivo» · pt-BR: «Scorely: Placar ao vivo» · en: «Scorely: Live Scores». En el iPhone se ve «Scorely». El nombre debe ser único en la App Store; si «Scorely» a secas está libre se puede usar, pero el añadido además ayuda en búsquedas. |
| Idioma principal | Español (México). Localizaciones: es-ES, pt-BR, en-US, en-GB. |
| Categoría principal | Deportes (SPORTS) |
| Categoría secundaria | Noticias (NEWS) |
| Precio | Gratis, sin compras dentro de la app |
| Copyright | 2026 Scorely (igual que el pie de la web) |
| Cifrado de exportación | `ITSAppUsesNonExemptEncryption = false` ya está en el Info.plist: la app solo usa HTTPS del sistema. App Store Connect no volverá a preguntar. |
| Iniciar sesión obligatorio | No. La cuenta es opcional. |

## 2. Textos por idioma

Límites de Apple: nombre 30 · subtítulo 30 · palabras clave 100 bytes · texto promocional 170 · descripción 4000. **Comprobado con script el 11-oct: todos cumplen.**

| Locale | Nombre | Subtítulo | Palabras clave (bytes) | Promocional |
|---|---|---|---|---|
| es-MX | 27 | 29 | 100 | 164 |
| es-ES | 27 | 29 | 94 | 160 |
| pt-BR | 23 | 27 | 92 | 162 |
| en-US | 20 | 27 | 92 | 154 |
| en-GB | 20 | 29 | 100 | 166 |

Descripciones: es 1.668 · pt 1.616 · en-US 1.532 · en-GB 1.538 caracteres.

### es-MX
- **Subtítulo:** Fútbol, tablas y estadísticas
- **Palabras clave:** marcador,goles,liga mx,partidos,hoy,pronósticos,tipsters,noticias,champions,libertadores,goleadores
- **Promocional:** Marcadores en vivo, tablas, estadísticas y noticias propias de tu país, con la hora local. Elige tu edición y sigue la Liga MX y el resto de ligas en un solo lugar.
- **Notas de la versión:** Primera versión de Scorely para iPhone: resultados en vivo, tablas, estadísticas, noticias por país, selector de edición, compartir y modo sin conexión.
- **URLs:** soporte https://scorely.tv/es-mx/sobre-scorely/#contacto · marketing https://scorely.tv/es-mx/ · privacidad https://scorely.tv/privacidad/

### es-ES
Igual que es-MX, pero las palabras clave cambian «liga mx» y «libertadores» por «laliga» y «premier»: marcador,goles,laliga,partidos,hoy,pronósticos,tipsters,noticias,champions,premier,goleadores. El texto promocional habla de LaLiga y la descripción pone primero LaLiga y España. Soporte https://scorely.tv/es-es/sobre-scorely/#contacto · marketing https://scorely.tv/es-es/

### pt-BR
- **Subtítulo:** Futebol, tabelas e notícias
- **Palavras-chave:** resultados,gols,brasileirão,jogos,hoje,palpites,tipsters,libertadores,champions,artilheiros
- **Promocional:** Placares ao vivo, tabelas, estatísticas e notícias próprias do seu país, no seu horário. Escolha a edição e acompanhe o Brasileirão e outras ligas em um só lugar.
- **URLs:** suporte https://scorely.tv/pt-br/sobre-o-scorely/#contato · marketing https://scorely.tv/pt-br/ · privacidade https://scorely.tv/privacidad/ (TODO: no hay versión en portugués)

### en-US
- **Subtitle:** Soccer stats, tables & news
- **Keywords:** results,goals,mls,nfl,mlb,nhl,fixtures,today,predictions,tipsters,premier league,top scorers
- **Promotional:** Live scores, tables, stats and our own news for your country, in your local time. Pick your edition and follow soccer, NFL, NBA, MLB and NHL in one place.
- **URLs:** support https://scorely.tv/en-us/about/#contact · marketing https://scorely.tv/en-us/ · privacy https://scorely.tv/en-gb/privacy/

### en-GB
- **Subtitle:** Football tables, stats & news
- **Keywords:** results,goals,premier league,fixtures,today,predictions,tipsters,champions league,top scorers,soccer
- **Promotional:** Live scores, tables, stats and our own news for your country, in your local time. Pick your edition and follow the Premier League and every other league in one place.
- **URLs:** support https://scorely.tv/en-gb/about/#contact · marketing https://scorely.tv/en-gb/ · privacy https://scorely.tv/en-gb/privacy/

### Descripción (es-MX; las demás en `fastlane/metadata/<locale>/description.txt`)

> Scorely te da los resultados en vivo de fútbol, básquet y más deportes, con los horarios en la hora de tu país.
>
> Qué encuentras en Scorely: marcadores en vivo que se actualizan cada 30 segundos · partidos de hoy y próximos · tablas de Liga MX, Liga 1, LaLiga, Premier, Champions, Libertadores, Sudamericana… · ficha de partido, equipo y jugador · goleadores, asistencias y tarjetas · resultados y archivo · noticias propias por país · NBA, MLB, NHL, fútbol americano y MMA · pronósticos de la comunidad y ranking de tipsters, solo con puntos e insignias, sin dinero.
>
> Hecha para el iPhone: barra de pestañas (Hoy, Resultados, Noticias, Ajustes) · selector de edición con los 9 países · compartir nativo · aviso sin conexión con recarga · Ajustes (edición, borrar caché, privacidad, contacto, versión).
>
> La cuenta es opcional. Scorely no acepta apuestas ni pagos y la app no enlaza a casas de apuestas. Contenido para mayores de 18 años.

Decisiones sobre el texto:
- **Avisos de gol y widget ya se prometen (9-nov, v1.2.0)**: están en el build y la descripción los nombra. Ojo: necesitan la rama de servidor publicada y la clave APNs, o el revisor verá el widget vacío.
- **Ninguna palabra clave sobre apuestas o cuotas** («apuestas», «cuotas», «bet», «odds»). Atraerían una revisión con la norma 5.3 y no van con lo que la app enseña.
- Las funciones de iPhone (pestañas, selector, compartir, sin conexión, ajustes) son las que me pasaron como parte de la app. **Hay que comprobar que todas estén en el build que se envíe**: Apple rechaza una descripción que promete algo que la app no hace (norma 2.3).

## 3. Clasificación por edad (cuestionario nuevo, 4+/9+/13+/16+/18+)

**Resultado recomendado: 18+.**

| Pregunta del cuestionario | Respuesta | Por qué |
|---|---|---|
| Juegos de azar (*Gambling*: «apostar con dinero real o con moneda canjeable por dinero») | **No** | En Scorely no se apuesta, no se deposita y los puntos no se canjean. |
| Juegos de azar simulados (*Simulated Gambling*: «apostar sin dinero real») | **Frecuente** | Los pronósticos de la comunidad (picks 1X2 y más/menos con puntos, rachas y ranking de tipsters) son, en la práctica, apuestas sin dinero. Es la función más visible después de los resultados. **«Frecuente» da 18+ por sí solo.** |
| Concursos (*Contests*) | **Frecuente** | Ranking de tipsters y la sección «Retos». Por sí solo daría 13+. |
| Cajas de botín | No | |
| Violencia, sexo o desnudez, terror, palabrotas | No | Alguna nota puede citar una pelea o una sanción, pero no hay contenido gráfico. En MMA hay carteleras y resultados, sin vídeo violento propio. Si Apple insiste: «Violencia realista: poco frecuente», que da 13+ y no cambia el 18+. |
| Alcohol, tabaco o drogas | No (o «Poco frecuente» si se quiere ir sobre seguro por patrocinadores de cerveza en las fotos de estadio; no cambia nada) | |
| Temas médicos o de salud | No | Las lesiones salen en las noticias, pero no hay información médica. |
| Contenido generado por usuarios | **Sí** | Nombres de usuario y perfiles públicos de tipsters con sus pronósticos. |
| Mensajes y chat | No | No hay chat ni mensajes entre usuarios (según la ficha de Play). |
| Publicidad | **Sí** | Aunque la app oculta los banners de casas, la web tiene banners internos y un panel de campañas CPM/CPC por país que pueden mostrar publicidad pagada. Si se asegura que en la app no sale ninguna campaña pagada → «No». No cambia la edad. |
| Acceso web sin restricciones | **No** | La app solo navega por scorely.tv. Los enlaces externos se abren en Safari y /ir/ está bloqueado. Si se respondiera «Sí», daría 16+. |
| Controles parentales / verificación de edad | No | La web solo declara «mayores de 18», sin comprobarlo. |

Por qué 18+ es lo correcto y además conviene:
1. Encaja con lo que ya se declara en todas partes: la política de privacidad («dirigido a mayores de 18»), la ficha de Play (solo 18+) y la descripción.
2. La app muestra cuotas, probabilidades y un juego de pronósticos. Si se declara menos y el revisor lo ve, rechaza por clasificación incorrecta (norma 2.3.6) o la sube él. Con 18+ esa discusión no existe.
3. Con 18+ la app no aparece para cuentas de menores con Tiempo de uso, que es justo lo que se quiere.

Brasil y Australia tienen tablas propias, que se calculan solas con las mismas respuestas. En Brasil el resultado sale como A18.

## 4. Capturas obligatorias (iPhone)

Normas de Apple consultadas el 11-oct-2026:
- **Obligatorio:** un juego para iPhone de pantalla grande. Puede ser con Dynamic Island de 6,9" (1320 × 2868, 1290 × 2796 o 1260 × 2736 px en vertical) o, si no se da ese, con Face ID de 6,5" (1284 × 2778 o 1242 × 2688 px). La página de Apple también pide al menos una captura de iPhone con Dynamic Island mediano de 6,3" (1206 × 2622 o 1179 × 2556 px). Si falta, App Store Connect escala el juego grande. Lo seguro es subir los dos tamaños.
- De 1 a 10 capturas por tamaño, en PNG o JPG sin transparencia. Recomendado: **6 capturas en vertical a 1320 × 2868** (más el juego de 1206 × 2622), una por idioma o al menos una en español y otra en inglés.
- Ninguna captura debe enseñar cuotas, marcas de casas de apuestas ni banners. Sí deben verse la barra de pestañas, el selector de edición y la hoja de compartir, para defender la norma 4.2.
- Se hacen con el simulador de iPhone 17 Pro Max e iPhone 17 Pro y la app ya compilada. Van en `fastlane/screenshots/<locale>/`. **TODO: aún no existen.**
- Si la app sigue con iPad activado (punto 0.5), también hacen falta capturas de iPad de 13" (2064 × 2752).

## 5. Privacidad de la app (App Privacy)

### ¿Hay seguimiento (*tracking*)? Recomendación: **No**, con un cambio previo

Apple llama seguimiento a cruzar los datos de la app con datos de terceros para publicidad dirigida o para medir publicidad, o a pasarlos a un intermediario de datos.
- A favor del «No»: dentro de la app no hay anuncios de terceros (los de casas se ocultan) y la política dice «no cedemos tus datos a terceros para su publicidad».
- En contra, hoy: `medicion/README.md` dice que GA4 tiene las **Señales de Google ACTIVADAS** y que el Consent Mode da `ad_storage` concedido fuera del EEE (gcs=G111). Las Señales cruzan la visita con la cuenta de Google del usuario para publicidad. Con eso puesto, lo honesto es «Sí, seguimiento», y entonces la app debe pedir permiso con la ventana de **App Tracking Transparency** antes de cargar GTM.
- **Qué hacer (TODO de código):** cuando la página está dentro de la app (clase `en-app` / `sc_app=1`), poner en el consentimiento `ad_storage`, `ad_user_data` y `ad_personalization` en `denied`, y en GA4 `allow_google_signals: false`. Hecho eso, la respuesta es **«No, no hacemos seguimiento»** y no hace falta ATT. Si no se hace, la respuesta es «Sí» y hay que implementar ATT (y añadir `NSUserTrackingUsageDescription`).

### Datos que se recogen (todo según /privacidad/)

| Tipo de dato (Apple) | ¿Se recoge? | Uso | ¿Vinculado al usuario? | ¿Seguimiento? |
|---|---|---|---|---|
| Información de contacto → **Correo electrónico** | Sí (cuenta opcional) | Funcionalidad de la app | Sí | No |
| Información de contacto → **Nombre** | Sí (cuenta opcional) | Funcionalidad de la app | Sí | No |
| Identificadores → **ID de usuario** (nombre de usuario, ID de cuenta) | Sí | Funcionalidad de la app | Sí | No |
| Identificadores → **ID de dispositivo** (ID de cliente de GA4 en la cookie `_ga`) | Sí, si se aceptan las cookies de medición | Analíticas | No (GA4 no recibe el ID de la cuenta: el dataLayer no manda user_id) | No (tras el cambio de arriba) |
| Uso → **Interacción con el producto** (páginas vistas, clics, desplazamiento, tiempo en página, compartir) | Sí, con consentimiento | Analíticas | No | No |
| Uso → **Otros datos de uso** (pronósticos, votos, favoritos, tipsters seguidos, puntos e insignias) | Sí (cuenta) | Funcionalidad de la app | Sí | No |
| Contenido del usuario → **Otro contenido del usuario** (pronósticos públicos en el perfil de tipster) | Sí (cuenta) | Funcionalidad de la app | Sí | No |
| Ubicación → **Ubicación aproximada** | Sí: GA4 guarda el país o la ciudad aproximados | Analíticas | No | No |
| Diagnóstico (fallos, rendimiento) | **No**: no hay SDK de fallos. TODO: si se añade Crashlytics o Sentry, marcar «Sí». | | | |
| Ubicación precisa, contactos, fotos, audio, salud, finanzas, compras, historial de navegación, búsquedas, mensajes | **No** | | | |

Notas:
- La dirección IP que usa Cloudflare para frenar abusos se trata al momento y no se guarda. Según Apple, eso no es «recoger».
- La contraseña se guarda solo como hash y no es un tipo de dato aparte en el formulario de Apple.
- La suscripción push solo existe en la web y en Android. En iPhone no aplica mientras no haya avisos nativos. Si se añaden, «ID de dispositivo» pasa a usarse también para «Funcionalidad de la app».
- URL de la política: https://scorely.tv/privacidad/ (en inglés, https://scorely.tv/en-gb/privacy/).

## 6. Precio y disponibilidad

- **Precio:** gratis, sin compras dentro de la app. El «premium» de la web es solo interfaz. **TODO:** si algún día se cobra dentro de la app iOS, tiene que ser con compras de Apple (norma 3.1.1).
- **Países:** se recomienda **publicar solo en los 9 mercados de la web**: Perú, México, Colombia, Chile, Argentina, España, Brasil, Reino Unido y Estados Unidos. Es lo mismo que se recomendó en Play.
  - La norma 5.3.4 (licencias y restricción por zonas) solo afecta a las apps de **juego con dinero real**. Scorely no lo es, así que en rigor podría publicarse en todo el mundo.
  - Aun así, abrirla a «resto del mundo» trae riesgo y ningún beneficio: no hay edición ni hora local para esos países, y en algunos el revisor o la ley local tratan como contenido de apuestas cualquier cosa con cuotas (China continental, varios países del Golfo, Corea del Sur, Turquía). **No incluir China continental en ningún caso** (además pide licencia ICP).
  - **Brasil:** Jose decidió el 7-oct que en la web de Brasil se mantiene la marca de la casa junto a las cuotas. Si dentro de la app las cuotas siguen mostrando una marca de casa que no tiene licencia en Brasil, choca con la ley brasileña de publicidad de apuestas (14.790/2023, solo operadores autorizados). Hay que comprobar que la regla `en-app` oculte también esa marca en las cuotas. Si no, conviene sacar Brasil del primer lanzamiento.
  - **Reino Unido y España:** sin problema mientras la app no muestre banners ni enlaces a casas (es lo que hace la clase `en-app`).

## 7. Riesgos de rechazo y cómo los cubre la app

| Norma | Riesgo | Cómo se cubre | Qué falta |
|---|---|---|---|
| **4.2 / 4.2.2 Funcionalidad mínima** («no un sitio web reempaquetado») | **Alto.** Es una vista web de scorely.tv. | Partes nativas: barra de pestañas, selector de edición nativo, hoja de compartir del sistema, pantalla sin conexión con reintento, deslizar para recargar, Ajustes nativos (edición, borrar caché, privacidad, contacto, versión), enlaces externos en Safari. Además, contenido propio (noticias por país, estadísticas, pronósticos), no un agregador de enlaces. | Que todo eso esté en el build. Para ir más seguro: avisos de gol nativos (APNs) o un widget de partidos, que son lo que más convence a un revisor. Contarlo en las notas (ya está). |
| **5.3 Apuestas** | **Medio.** El nombre de dominio «.bet», las cuotas, los pronósticos y el ranking de tipsters. | La app oculta `[data-afi]`, `a[href^="/ir/"]`, `a[rel~=sponsored]` y `[data-operador]` (regla `html.en-app` en vivo) y bloquea /ir/. Los puntos no valen dinero. Clasificación 18+. Las notas del revisor lo explican. Sin palabras clave de apuestas. | Que las capturas no muestren cuotas. **HECHO en la app (11-oct):** dentro de la app la palabra DraftKings se quita o se cambia por «el mercado» en todos los textos de cuotas (la web no cambia). Las reseñas de casas del blog están en `_no-publicar`: que siga así. |
| **5.1.1(v) Borrar la cuenta** | **Muy alto hoy.** | La nota dice «Account > Delete account». | **Construirlo** (punto 0.1). |
| **2.1 Información completa** | Alto si falta la cuenta demo. | La cuenta es opcional y todo se ve sin entrar. | Cuenta demo con pronósticos y favoritos ya hechos (punto 0.2). |
| **5.1.2 / App Privacy** | Medio: las respuestas no coinciden con lo que hace GA4. | Tabla del punto 5. | Apagar el uso publicitario de GA4 dentro de la app, o poner ATT (punto 0.4). Actualizar la política para nombrar la app de iPhone (punto 0.6). |
| **2.3 Metadatos exactos** | Bajo. | Los textos solo prometen lo que hay en la web y en la lista de funciones nativas. Sin avisos de gol. | Revisar las capturas contra el build final. |
| **4.8 Iniciar sesión con Apple** | Ninguno hoy. | El login es con correo propio, sin Google ni Facebook. | Si se añade el inicio de sesión con Google, hay que añadir también el de Apple. |
| **5.2 Propiedad intelectual** | Bajo. | Datos de ESPN, Sportmonks y TheSportsDB citados en el pie. Escudos y fotos según la web. | Nada nuevo para la app. |

## 8. Información para la revisión (`review_information/`)

- Nombre y apellido: **TODO** · Teléfono: **TODO** · Correo: contact@scorely.tv (falta confirmar que alguien lo lee).
- Usuario demo: **TODO** (lo rellena `generar_metadata.py` cuando exista `~/.credentials/scorely-app-review.txt`). Contraseña: se pasa al subir y nunca se guarda en el repositorio (`demo_password.txt` queda con TODO).
- Notas (en inglés, `notes.txt`): qué es la app, que no permite apostar ni enlaza a casas, que oculta banners y bloquea /ir/, que los puntos no valen dinero, las funciones nativas, la cuenta opcional y cómo se borra: Account > Delete account.

## 9. Subida con fastlane (cuando haya build y cuenta de Apple Developer)

```
cd ios/app-store
fastlane deliver --metadata_path fastlane/metadata --skip_binary_upload --skip_screenshots \
  --app_identifier bet.scorely.app --force
```
La primera vez, la ficha de la app (bundle y SKU) se crea en App Store Connect. La clasificación por edad, App Privacy, los países y el precio se rellenan en la web de App Store Connect con los puntos 3, 5 y 6 (deliver no los sube todos).
