# Registro de cambios

## 0.9.17 — Zoom para el código QR y aviso de errores (29 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.16` y etiqueta `v0.9.16`.

- **Zoom al escanear el QR de la moto**: botones x1, x2, x3 y x5, o pellizcando la imagen; al tocar
  el código, la cámara lo enfoca.
- **Aviso si la app se cierra por un error**: la próxima vez que se abre, Inicio lo dice y deja
  compartir el detalle. No se envía solo a ningún sitio ni lleva la clave del Wi-Fi.

## 0.9.16 — La hora con el tono de la canción (25 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.15` y etiqueta `v0.9.15`.

- **La hora sobre la música y la letra** ya no lleva un borde de otro color: es un cristal oscuro
  con el tono de la canción que deja ver los colores de la portada, con los números en blanco. Se
  lee con cualquier portada. Sobre el mapa sigue con los colores del tema.

## 0.9.15 — Conectar más rápido y la guía en el Apple Watch (24 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.14` y etiqueta `v0.9.14`.

- **«Conectar a la moto» en el Centro de control** (y en la pantalla bloqueada): abre MotoLink y
  conecta. Se agrega tocando «+» al editar el Centro de control y buscando MotoLink.
- **Siri y Atajos**: «Oye Siri, conecta MotoLink».
- **Botones en la Actividad en vivo** de la guía: «Terminar ruta» y «Detener moto», sin abrir la app.
- **La guía en el Apple Watch** (watchOS 11): diseño propio en el Smart Stack con flecha,
  distancia, calle y los dos botones (sin instalar nada en el reloj).
- La Actividad en vivo ahora pide iOS 18 (la app sigue funcionando en iOS 16 y 17, sin ella).
- La app del Apple Watch de la 0.9.14 sigue en el código para cuando haya cuenta de desarrollador.

## 0.9.14 — MotoLink para Apple Watch (24 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.13` y etiqueta `v0.9.13`.

- **App para Apple Watch** (watchOS 10 o más nuevo), dentro del mismo `.ipa`. Es un control
  remoto del iPhone (el reloj no se conecta a la moto):
  - **Moto**: «Conectar a la moto» y «Detener», con el estado del enlace, y el próximo giro
    (flecha, distancia, calle y hora de llegada) mientras guía.
  - **Música**: anterior, pausa y siguiente de Apple Music o Spotify (el que elegiste).
  - **Destinos**: Casa, Trabajo, favoritos y recientes; tocar uno calcula la ruta en el iPhone
    y empieza la guía sola.
- Si el iPhone no responde, el reloj deja el pedido en cola y avisa.
- Con un Apple ID gratis, Sideloadly puede quitar la app del reloj al instalar: hay que revisarlo.
- Los PR también se compilan en GitHub (sin publicar release).

## 0.9.13 — Viajes largos por etapas, mapas al día y aviso de frontera (7 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.12` y etiqueta `v0.9.12`.

- **Viajes largos sin dividirlos a mano**: la app calcula sola las etapas (por carreteras
  principales) y las une en una sola ruta, hasta unos 2000 km.
- **Aviso de frontera**: a 15 km y a 1,5 km de cruzar a otro país («Entras a El Salvador en
  12 km. Ten a mano los papeles de la moto.»). Las rutas que cruzan lo indican al elegirlas.
- **Mapas al día**: la app revisa la lista una vez al día y avisa en «Más» si hay una versión
  nueva de tus mapas; «Actualizar todos» en «Mapas». Cada mes GitHub vuelve a armar los mapas con
  datos nuevos y propone la lista con un PR.
- **Espacio**: «Mapas» muestra cuánto ocupan tus mapas y cuánto queda libre, y avisa antes de
  descargar uno que no cabe.
- Las actualizaciones bajan la misma variante (completa o ligera) que ya tenías.
- GitHub Actions: `actions/checkout` v6.1.0 (Node 24).
- Datos © colaboradores de OpenStreetMap (ODbL).

## 0.9.12 — Frontera, rutas entre países y mapas de América (6 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.11` y etiqueta `v0.9.11`.

- **Más mapas para descargar** (uno a uno, solo el que pidas): México, Sudamérica (Brasil por
  regiones), Estados Unidos por estado y Canadá por provincia. Mismo diseño que el de Guatemala.
  Llegan por el catálogo de la rama principal: no hace falta otra versión de la app para agregarlos.
- **Junto a una frontera se dibujan los dos países** (si tienes los dos mapas), cada uno con sus nombres.
- **Rutas que cruzan de un país a otro** con los mapas instalados. Hasta unos 250-300 km de una vez;
  los viajes más largos se hacen por etapas, y si falta el mapa del destino la app lo dice.
- **La búsqueda sin internet busca en todos tus mapas** (primero el país donde estás).
- «Mapas»: regiones en orden (Centroamérica, Norteamérica, Estados Unidos, Canadá, Sudamérica) y
  buscador de estado o provincia.
- Arreglo: los nombres de calles guardados por cuadro ya no se mezclan entre países.
- Datos © colaboradores de OpenStreetMap (ODbL).

## 0.9.11 — Mapas de otros países (6 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.10` y etiqueta `v0.9.10`.

- **Nuevo apartado «Mapas»** (Más › Mapas). Guatemala sigue viniendo con la app. Los demás países
  se descargan uno a uno, solo si la persona lo pide: Belice (5 MB), Costa Rica (17 MB),
  El Salvador (13 MB), Honduras (30 MB), Nicaragua (35 MB) y Panamá (13 MB). Opción «Mapa ligero»
  sin edificios (pesa menos). Se pueden actualizar y borrar.
- Se arman con la **misma herramienta y el mismo estilo** que el de Guatemala (Tools/OSM/build_cfmap.py),
  desde Geofabrik, y se publican en la versión «mapas» del repositorio. La app solo baja los del
  catálogo de la rama principal (Tools/OSM/mapas.json) y comprueba su huella SHA-256.
- La app **usa el mapa del país donde estás**. En la frontera se queda con el que ya usa hasta salir
  de él. Si entras a un país del catálogo sin su mapa, lo ofrece («Ahora no» lo calla 7 días).
- Datos © colaboradores de OpenStreetMap (ODbL).
- Pendiente: Sudamérica y Norteamérica; ver los dos países a la vez junto a la frontera y rutas
  que crucen de un país a otro.

## 0.9.10 — Clave del Wi-Fi desde el QR y arreglos del editor (6 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.9` y etiqueta `v0.9.9`.

- **Clave del Wi-Fi de la moto desde su QR** (Inicio › «Escanear el QR de la moto»): la cámara lee
  el código de «Conéctese con el teléfono móvil», saca la red y la clave, la muestra y la copia
  (se borra del portapapeles en 5 minutos) para pegarla en Ajustes › Wi-Fi. Se guarda solo en el
  Llavero del iPhone. La app no se une sola a la red (necesita un permiso de Apple de pago). Solo
  se lee la pantalla: no cambia nada en la moto.
- **Sin «Reloj»** en el editor: la hora ya va arriba en medio; si estaba encendido, se apaga.
- **Recuadros del editor** en su sitio: salen del mismo cálculo que la pantalla de la moto (hora
  centrada, franja del próximo giro).
- **El aviso flotante no tapa los botones** de la música (si los taparía, va arriba).
- **«Buscar letras de nuevo»** es un botón de verdad y dice qué encontró.

## 0.9.9 — «Letra» como apartado propio (6 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.8` y etiqueta `v0.9.8`.

- **Nuevo apartado «Letra»** en el editor de diseños: Mapa, Música, Letra, Avisos… Si la música y
  la letra quedan una junto a la otra, se dibujan como **un solo bloque** con la portada de fondo
  (reproductor arriba y letra abajo; o lado a lado). Nuevos diseños: «Música + Letra» y
  «Mapa + Música + Letra».
- **Avisos aparte**: en los diseños con «Letra» y sin zona de avisos, el aviso sale como tarjeta
  flotante (sobre el mapa o encima de la letra) y se quita solo. Con zona de avisos, esa zona ya no
  se usa para la letra.
- **Sin letra**: en lugar del mensaje, la portada, el nombre y los botones van en medio (como Spotify).
- **«Llenar la línea al cantarse»** se puede apagar (Música › Letra y Personalización).
- **Crédito de LRCLIB** más pequeño, en una pastilla como la de OpenStreetMap.
- Los botones anterior, reproducir y siguiente quedan centrados en el bloque.
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## 0.9.8 — Letra estilo Apple Music, más letras y arreglos (5 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.7` y etiqueta `v0.9.7`.

- **Letra estilo Apple Music en la moto**: con el diseño «Música + Avisos», la letra encendida,
  sin avisos y sin ruta en curso, la pantalla pasa a «Música + Letra»: la portada desenfocada de
  fondo moviéndose despacio, el reproductor a la izquierda y la letra a la derecha. La línea que
  suena va grande y se llena de izquierda a derecha mientras se canta; las demás van más tenues
  y desenfocadas según la distancia, y la letra sube con un movimiento corto al cambiar de línea.
  La hora va centrada sobre la letra y, solo en ese modo, toma los colores de la canción (fondo
  oscuro del tono de la portada, borde de su color fuerte y números claros, siempre legibles).
  Si llega un aviso o hay una ruta, vuelve el diseño de siempre.
- **El panel de la letra** en los demás diseños usa el mismo estilo (en la pantalla dividida la
  tarjeta de la música sigue aparte, como se aprobó en 0.9.2).
- **Letra en el iPhone**: en Música, «Ver la letra en el iPhone» abre una pantalla con la
  portada de fondo, la línea que suena resaltada y los botones de reproducción.
- **Más letras desde LRCLIB**: se busca también con el título limpio (sin «- Remastered»,
  «(feat. …)», «[…]»), con el primer artista y con una búsqueda libre; se elige la que coincide
  en título, artista y duración. Si solo hay letra sin sincronizar, se muestra «aproximada»
  (tiempos repartidos en la canción y sin el relleno de la línea).
- **«Buscar letras de nuevo»** (Música y Personalización): vuelve a buscar las canciones que no
  tenían letra. Además, las canciones sin letra se vuelven a buscar solas después de 24 h. Las
  letras encontradas se guardan en el iPhone (caché) para no buscarlas cada vez.
- **Lluvia**: el aviso solo sale con 40 % de probabilidad o más (el 4 de diciembre avisó con 0 %
  porque bastaban unos milímetros en el pronóstico).
- **Favoritos**: cambiar el nombre ya funciona (la ventana se cerraba al salir de la búsqueda);
  al guardar una estrella desde «Recientes» o con «Guardar en favoritos» se pide el nombre.
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## 0.9.7 — Spotify sin estar tocando «Conectar» (4 de diciembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.6` y etiqueta `v0.9.6`.

- **Un solo toque**: si el permiso de la conexión local de Spotify venció (dura una hora) o
  Spotify estaba dormido, «Conectar» ya no falla una y otra vez con «Connection attempt failed»:
  abre Spotify un instante, renueva el permiso y regresa solo a MotoLink.
- **La conexión local es opcional**: con la sesión por internet iniciada, el tablero muestra la
  canción, la portada y la letra sin tocar nada. Mientras tanto la pantalla de Música dice
  «Usando Spotify por internet» (punto azul) en lugar del mensaje de error.
- Con el iPhone bloqueado la conexión local sigue sin poder rehacerse (límite de Spotify en
  iOS); para eso está la sesión por internet.
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## 0.9.6 — Las paradas largas no cuentan como tráfico (26 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.5` y etiqueta `v0.9.5`.

- En el viaje a Casa del 26 de noviembre hubo una parada de unos 10 min con la moto apagada;
  la llegada quedó en 62 min reales y se aprendió ×1.92 para las 17 h. Ahora las paradas de más
  de 3 min sin moverse (gasolinera, compras, moto apagada) se descuentan del tiempo real antes de
  aprender; los semáforos y el tráfico lento sí cuentan. El registro muestra
  «[RUTA] paradas largas: N min».
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## 0.9.5 — Menos batería: codificador por hardware y sin reintentos inútiles de Spotify (26 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.4` y etiqueta `v0.9.4`.

- **Codificador de vídeo por hardware todo el viaje**: en el viaje del 26 de noviembre, tres
  cambios seguidos a segundo plano al arrancar dejaron los 35 min en el codificador por software
  (gasta más batería). Ahora los fallos justo después de pasar a (o volver de) segundo plano no
  cuentan para cambiar a software, y si aun así queda en software, al minuto sin fallos vuelve
  solo al de hardware.
- **Spotify sin reintentos inútiles**: con el iPhone bloqueado iOS no deja rehacer la conexión
  local de Spotify (60 intentos fallidos en 34 min). Si ya se lee por internet, ya no se intenta
  hasta desbloquear o abrir MotoLink.
- La ruta de las 09:09 de ese viaje (vuelta en U a los 9 km hacia Avenida Petapa) se revisó: bajó
  la distancia total de 24.0 a 22.4 km y el camino que tomaste quedó casi igual de largo; no era
  un desvío.
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## 0.9.4 — Hora de llegada que aprende el tráfico de tus viajes (25 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.3` y etiqueta `v0.9.3`.

- **Llegada más realista en hora pico**: los viajes a Casa de las 17 h tardaron 42 y 37 min sobre
  17 calculados, pero cada vez la app empezaba con el ×1.70 fijo (≈29 min). La ruta elegida era
  correcta: el retraso era el tráfico. Ahora, al llegar, se guarda el ritmo real de esa franja
  (entre semana o fin de semana, y hora de salida) y la próxima ruta a esa hora empieza con él
  (con esos dos viajes, ×2.08 ≈ 35 min). Se mezcla 60 % / 40 % para que un día raro no lo
  desajuste; no cuentan viajes de menos de 5 min calculados ni los que tardan más de 4 veces.
- El tiempo real se mide desde que empieza el viaje, aunque haya recálculos (antes se reiniciaba
  en cada recálculo).
- Solo se guardan números por franja horaria en este iPhone (sin lugares ni recorridos).
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## 0.9.3 — Letra a pantalla completa y Spotify por internet más rápido (25 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.2` y etiqueta `v0.9.2`.

- **Sin franja negra en la letra**: en Música + Letra, el fondo de la portada cubre toda la zona,
  también la franja de arriba junto a la hora.
- **Spotify por internet con menos retraso**: con el iPhone bloqueado iOS no deja rehacer la
  conexión local de Spotify, así que la de internet es la que sostiene el tablero. Ahora pregunta
  cada 2 s mientras suena (4 s en pausa) y justo cuando termina la canción, para que el cambio de
  canción y la portada salgan casi al momento (unos 4–7 MB por hora).
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## 0.9.2 — Ajustes estéticos: colores del mapa, hora centrada y letra sobre la portada (25 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.1` y etiqueta `v0.9.1`.

- **Colores del mapa Póster en todo el tablero**: con el mapa propio en estilo Póster, la tarjeta
  de la maniobra, la barra del viaje, la hora y el fondo de la pantalla toman los colores del
  mapa (crema y carbón de día; carbón y ámbar de noche). La flecha del giro va en ámbar sobre
  carbón (día) o en carbón sobre ámbar (noche). Con el estilo Clásico y con Apple Maps no cambia nada.
- **Hora más grande y centrada**: arriba, en medio del espacio libre entre la tarjeta del giro y
  el borde del mapa (en pantalla completa y en pantalla dividida). Si no cabe, vuelve a la esquina.
- **Barra del viaje centrada** (Distancia · Restante · Llegada) en la zona del mapa de la pantalla dividida.
- **Letra sobre la portada**: el fondo de la letra es la misma portada de la canción, ampliada y
  desenfocada, con un velo para que el texto blanco se lea; cambia con cada canción. Sin portada,
  los colores de siempre. La tarjeta de música sigue con los colores de la portada.
- **Créditos**: sobre el mapa queda solo «© OpenStreetMap», más pequeño (lo exige su licencia);
  el crédito de prettymaps pasa a Más › Acerca de y al README.
- El logo de BERL sigue arriba de la señal de velocidad; con el Póster lleva una tarjetita para
  que no se pierda en el mapa.
- No cambia nada de la conexión con la moto: velocidad, RPM, marcha, combustible y testigos igual.

## Seguridad (sin número de versión, 25 de noviembre de 2026)

- El registro de diagnóstico de la extensión de transmisión solo se puede leer desde el propio iPhone
  (antes también desde otros equipos de la misma red Wi-Fi). La pantalla de Diagnóstico lo sigue mostrando igual.
- El aviso de lluvia envía la ubicación con unos 1 km de precisión (antes ~11 m); el pronóstico es el mismo.
- La vuelta de Spotify solo se acepta cuando MotoLink pidió el permiso.
- Flujos de GitHub fijados por SHA, análisis de código con CodeQL y Dependabot para las acciones.
- Política de seguridad (`SECURITY.md`) y documentación en `SECURITY/`.

## 0.9.1 — Spotify por internet y diagnóstico de la letra (25 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.9.0` y etiqueta `v0.9.0`.

- **Spotify por internet** (Más › Música › Spotify › «Iniciar sesión en Spotify»): en la prueba
  del 25 de noviembre la conexión local (App Remote) se cortó al pausar y los reintentos fallaron
  todos, aun con MotoLink en pantalla: Spotify solo la deja rehacer con su app abierta en
  pantalla. Ahora, cuando la conexión local no está, MotoLink pregunta a Spotify por internet
  (Web API) qué suena cada 4 s: título, artista, portada y tiempo, también con el iPhone
  bloqueado. Los botones de la moto (pausa, siguiente, anterior) siguen funcionando por internet
  (Spotify Premium). Solo se usa con la moto conectada o MotoLink en pantalla; unos 2–4 MB por
  hora. Requiere marcar «Web API» y agregar `cfmotolink://spotify-web` en la app de
  developer.spotify.com.
- Seguridad: inicio de sesión con PKCE (sin clave secreta), permiso guardado solo en el llavero
  del iPhone, «Cerrar sesión» lo borra (ver SECURITY/SECURITY_FIXES.md).
- **Letra**: el registro ahora dice si la opción está encendida, cuándo se busca la letra de
  una canción nueva y qué respondió LRCLIB.
- Incluye los cambios de seguridad de la rama `seguridad/protocolo` (registro de la extensión
  solo en el propio iPhone, lluvia con coordenadas de ~1 km, vuelta de Spotify validada, CodeQL).

## 0.9.0 — Spotify sin trabarse, letra de la canción, mapa «Póster» con edificios y correcciones (25 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.8.2` y etiqueta `v0.8.2`.

- **Spotify ya no se queda trabado** tras una pausa o una llamada: iOS duerme a Spotify y se
  cortaba la conexión; antes solo se reintentaba dos veces y luego al abrir MotoLink. Ahora se
  reconecta en cuanto iOS avisa que vuelve a sonar audio y, si no, sigue intentando (cada 5 s al
  principio, hasta cada 30 s). Mientras no hay conexión, la moto muestra la última canción en
  pausa con «Spotify · reconectando» (no un tiempo congelado como si sonara).
- **Letra de la canción** (Personalización › Música › «Letra de la canción en lugar de avisos»):
  letra sincronizada de LRCLIB, línea por línea. Ocupa el panel de Avisos (Música + Avisos) o la
  tarjeta de avisos sobre el mapa; sobre el mapa se quita a menos de 300 m de un giro, y si llega
  un aviso se muestra el aviso. Necesita internet; no todas las canciones tienen letra.
- **Mapa «Póster»** (Personalización › Mapa y navegación › Colores del mapa), inspirado en
  prettymaps de Marcelo Prates (AGPL-3.0): fondo crema, calles oscuras, parques con trama y
  edificios de colores al acercarse; de noche, la misma paleta apagada. Crédito en la moto:
  «© OpenStreetMap · prettymaps».
- **Edificios de toda Guatemala** en el mapa: 3,16 millones de edificios de OpenStreetMap en una
  sección aparte del archivo (las versiones anteriores la ignoran), guardados de forma compacta:
  los rectángulos con su esquina, un lado y el ancho; precisión de 0,9 m; 6,2 bytes por edificio
  (19,5 MB). El mapa pasa de 26 a 46 MB. En algunas zonas OpenStreetMap tiene pocos edificios.
- **Logo de BERL** encima de la señal de velocidad (o encima de la brújula si la calle no tiene
  límite conocido).
- **Retornos**: dos giros al mismo lado casi seguidos que dejan en sentido contrario (un retorno
  en una calle de doble vía) se anuncian como una sola indicación, «Da la vuelta en U en el
  retorno hacia …», en vez de «Gira cerrado a la izquierda» y otro giro a los 18 m.
- **Memoria**: el índice de la búsqueda sin internet se suelta a los 3 min sin buscar, al pasar
  a segundo plano o con un aviso de memoria de iOS; los nombres de calle preparados ya no crecen
  sin límite durante el viaje; en segundo plano se guardan menos cuadros del mapa.
- La «vuelta a la manzana» al salir de casa no se cambió: en OpenStreetMap falta un tramo de la
  36 Avenida porque en la realidad no conecta, así que la ruta es correcta.

## 0.8.2 — Guía en la pantalla bloqueada (23 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.8.1` y etiqueta `v0.8.1`.

- **Guía en la pantalla bloqueada y en la Dynamic Island** (Live Activity, iOS 16.2 o más
  reciente): el próximo giro con su flecha, la distancia, la calle, la hora de llegada, lo que
  falta y el límite de velocidad cuando se conoce. Empieza sola al iniciar la guía, se actualiza
  solo cuando cambia algo que se ve (como mucho cada 2 s) y se quita al cancelar; al llegar
  queda «Has llegado» 2 minutos. Se puede apagar en Personalización › Rutas. Sin servidores:
  todo se actualiza desde el iPhone.
- Nueva extensión dentro de la app (`CFMotoLinkLive`). Con un Apple ID gratuito en Sideloadly
  ocupa un identificador de app más (Apple limita cuántos se crean por semana).

## 0.8.1 — Límite de velocidad, opciones de ruta, mapa actualizable y avisos de lluvia (23 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.8.0` y etiqueta `v0.8.0`.

- **Límite de velocidad**: señal redonda junto a la brújula en la TFT y en el iPhone con el
  límite de la calle actual (cuando OpenStreetMap lo tiene: unas 6 000 calles de Guatemala). Se
  pone roja si se va más de 5 km/h por encima según el GPS. Es solo informativo; no toca la
  velocidad, RPM ni nada de la moto. Se puede apagar en Personalización › Rutas.
- **Opciones de ruta** (Personalización › Rutas): evitar terracería y evitar autopistas o
  carreteras troncales. No las prohíbe: las usa solo si no hay otra forma razonable.
- **Actualizar el mapa desde la app** (Personalización): descarga el mapa más reciente publicado
  en el repositorio, comprueba su huella SHA-256 y que se pueda leer, y lo usa desde el siguiente
  inicio. Se puede volver al mapa incluido en la app.
- **Avisos de lluvia** en la ruta (pronóstico de Open-Meteo, CC BY 4.0): al empezar la guía y
  cada 15 minutos revisa 4 puntos de la ruta a la hora en que se pasará por ellos; si es probable
  que llueva, lo avisa en la TFT, en el iPhone y por voz. Sin internet no hay aviso.
- Mapa nuevo con límites de velocidad y calles de terracería (las versiones anteriores de la
  app lo leen igual, ignorando esos datos).

## 0.8.0 — Seguridad, viajes guardados, «Llévame a casa» y compartir la llegada (19 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.7.6` y etiqueta `v0.7.6`.

- **Seguridad**: los puertos donde la app espera a la moto (10920–10922) solo aceptan la
  conexión de la moto (su IP, o la red Wi-Fi Direct 192.168.49.x donde solo están la moto y el
  iPhone). Un equipo en la misma red Wi-Fi (por ejemplo, un Wi-Fi público) ya no puede
  conectarse para ver la pantalla. El registro anota las conexiones rechazadas. No cambia el
  protocolo.
- **Viajes guardados** (Más › Viajes): se graban solos mientras hay enlace con la moto o
  navegación y la moto se mueve; se cierran tras 3 min sin moto ni navegación (o 10 min
  detenido). Cada viaje: recorrido en el mapa, distancia, duración, tiempo en movimiento,
  velocidad promedio y máxima (del GPS), destino; exportar como GPX y borrar. Se ignoran los
  saltos del GPS y los fijos imprecisos; los de menos de 300 m no se guardan. Solo en el iPhone.
- **«Llévame a casa» / «Llévame al trabajo»** con Siri y la app Atajos («Llévame a casa con
  MotoLink»): abre la app, calcula la ruta al destino guardado y empieza la guía sola. Si no hay
  Casa o Trabajo guardados, lo avisa. Botones de Casa y Trabajo sobre el mapa.
- **Compartir mi llegada**: botón en la barra del viaje que abre la hoja de compartir (WhatsApp,
  Mensajes…) con el destino, la hora estimada y un enlace a la ubicación actual. El usuario elige
  a quién y lo envía.
- Elegir destino manteniendo presionado el mapa ya existía; ahora el buscador lo explica.

## 0.7.6 — Sin vueltas junto al destino y logo de BERL más grande (19 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.7.5` y etiqueta `v0.7.5`.

- Si la moto se sale de la ruta **a menos de 200 m del destino** (por ejemplo, ya dentro del
  parqueo de un centro comercial, fuera de las calles del mapa), no se recalcula: se da por
  llegada. En el viaje del 19 de noviembre la app recalculó dos veces con vueltas sin sentido
  cuando Bertil ya estaba dentro de CC Pacífic Villa Hermosa.
- **Logo de BERL más grande**: en la pantalla de la moto pasa de 17 a 26 puntos de alto (mismo
  lugar y color, junto a «© OpenStreetMap»); en la app, de 46 a 66 en la portada y de 40 a 58 en
  «Acerca de».

## 0.7.5 — Llegada junto al destino y codificador por hardware (19 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.7.4` y etiqueta `v0.7.4`. Sale del registro de la
moto del 19 de noviembre a las 18:55 (2,5 km a «CC Pacífic Villa Hermosa»).

- **Llegada**: también se anuncia al estar a menos de 40 m del destino en línea recta (con GPS
  de ±35 m o mejor), aunque el GPS ponga la moto fuera de la calle, como al entrar a un parqueo,
  o al quedar a menos de 60 m del final y detenido. En el viaje la moto se apagó a unos 30 m sin
  que se anunciara la llegada.
- **Codificador de vídeo**: al reiniciarse (pasa al bloquear el iPhone o cambiar de app) se prueba
  siempre primero el de hardware, que gasta menos batería; el de software va primero solo si
  el hardware falló hace menos de 10 s. Antes se alternaba y, con dos cambios a segundo plano,
  el viaje entero quedaba en software (batería del 80 % al 75 % en 12 min).
- No cambia la conexión ni el protocolo con la moto, ni la ruta.

## 0.7.4 — Hora de llegada con tráfico y claves fuera del registro (19 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.7.3` y etiqueta `v0.7.3`. Sale de la prueba en la
moto del 19 de noviembre (27 min calculados que fueron 56 a la hora pico).

- **Hora de llegada con tráfico** (rutas de OpenStreetMap): al empezar se corrige según la hora y el
  día en Guatemala (lunes a viernes 6:00–9:00 ×1,6; 16:30–19:30 ×1,7; resto del día ×1,25; noche ×1;
  fines de semana ×1,15 de día). Ya en camino se ajusta con el ritmo real: después de 2 min y 500 m
  empieza a pesar, y a los 4 km manda del todo; se suaviza para que no salte en cada semáforo.
  Tras un recálculo se conserva el ritmo aprendido. Las rutas de Apple ya traen el tráfico: solo
  se ajustan con el ritmo real. Las tarjetas de rutas también muestran el tiempo con tráfico.
  No cambia la ruta ni las indicaciones.
- El registro anota la corrección al empezar y, al llegar, los minutos reales frente a los calculados.
- **Claves fuera del registro**: las que manda la moto (`password`, `pwd`, `btPin`…) salen como
  «•••» para poder compartir el registro. Lo que se envía y recibe de la moto no cambia.

## 0.7.3 — El mapa guardado busca todos los lugares con nombre (19 de noviembre de 2026)

Respaldo de la versión anterior: etiqueta `v0.7.2` (y rama `backup/v0.7.1`).

- El mapa de Guatemala ahora incluye **todos los lugares con nombre** de OpenStreetMap: negocios de
  cualquier tipo, oficinas, bodegas, edificios con nombre, residenciales y colonias, consultorios,
  bares, volcanes… De unos 43 000 lugares buscables se pasa a unos 72 000 (el mapa pesa 0,8 MB más).
  Ejemplo: «Ofibodegas Zona 5», «Empresarial la Pradera Ofibodegas», «Ofibodegas Centro Sur».
- Si una palabra es un tipo de lugar («gasolinera», «farmacia»), primero salen los lugares de
  ese tipo cerca; los negocios que solo se llaman así van después.
- Un lugar dibujado con varios edificios vecinos sale una sola vez.
- Revisado en OpenStreetMap completo: «Ofibodegas Internaranjo Empresarial» y «Liceo Richmond»
  no están en OpenStreetMap; para esos, pegar el enlace o las coordenadas de Google Maps, o
  agregarlos en openstreetmap.org (entran en el siguiente armado del mapa).

## 0.7.2 — Más lugares: coordenadas, enlaces, destinos guardados y búsqueda en internet (19 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.7.1` y etiqueta `v0.7.1`. No cambian la conexión
con la moto, el vídeo, el protocolo, los indicadores originales, el dibujo del mapa ni el cálculo
de rutas.

- **Pegar una ubicación** en el buscador: coordenadas (`14.6349, -90.5069`, con espacio, entre
  paréntesis, al revés o en grados/minutos/segundos), enlaces de Google Maps (largos y cortos
  `maps.app.goo.gl`), Apple Maps, Waze, OpenStreetMap y `geo:`. En los enlaces de Google se toma el
  lugar marcado (`!3d…!4d…`), no el centro de la vista. Los enlaces cortos se abren con internet
  y solo se leen sus direcciones (no el contenido de las páginas). Botón «Pegar ubicación» al
  tocar el buscador (sin el aviso de «permitir pegar»).
- **Destinos guardados**: ☆ en la tarjeta de la ruta → Casa, Trabajo o favorito. Aparecen al tocar
  el buscador y al escribir su nombre. Mantener presionado para cambiar el nombre o quitarlo.
- **Recientes**: los últimos 8 destinos, sin repetir; se pueden guardar desde ahí.
- **Buscar en internet** (modo OpenStreetMap): fila al final de los resultados que consulta
  OpenStreetMap en línea (Nominatim) solo al tocarla, como máximo una vez por segundo, limitada a
  Guatemala y priorizando lo cercano. Encuentra direcciones y lugares que no vienen en el mapa
  guardado. Sin conexión lo avisa y la búsqueda sin internet sigue igual.
- Por qué faltan lugares desde la 0.7: el modo OpenStreetMap ya no usa el buscador de Apple (sus
  datos no se pueden usar sobre un mapa que no es de Apple) y OpenStreetMap no tiene todos los
  negocios de Guatemala. Para esos: búsqueda en internet, o pegar el enlace o las coordenadas.

## 0.7.1 — Nuevo nombre: MotoLink (19 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.7` y etiqueta `v0.7` (ver `docs/ROLLBACK.md`).
Solo cambian el nombre, el ícono y la marca; no cambian la conexión Wi-Fi Direct, el vídeo H.264,
el protocolo con la moto ni sus indicadores, el mapa, la ruta ni la música.

- **Nombre MotoLink** en el iPhone, en la app, en los permisos y en la transmisión de pantalla. El
  identificador interno (`io.github.cfmotolink.app`) no cambia: se instala encima de la 0.7 y se
  conservan los ajustes.
- **Ícono nuevo** (la moto con el eslabón azul), diseño de Bertil.
- **Logo de BERL**: en la pantalla de la moto, pequeño y tenue junto a «© OpenStreetMap» (abajo a
  la izquierda del mapa, del mismo color); en la app, al final de la portada y en «Acerca de».
  Con Mapas de Apple no se dibuja, para no acercarlo a su logotipo.

## 0.7 — Mapa propio de OpenStreetMap (18 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.6.5`, etiqueta `v0.6.5`, publicación `build-16` y
carpeta `BACKUP_ORIGINAL_0.6.5` con sus huellas SHA-256 (ver `docs/ROLLBACK.md`). No cambian la
conexión Wi-Fi Direct, el vídeo H.264, el protocolo con la moto ni sus indicadores, la música, la
distribución de los modos ni el modo día/noche. Detalles: `docs/DISENO_0.7.md`.

### Mapa de Guatemala dentro de la app (modo nuevo, el de serie)
- **Todo con OpenStreetMap**: el mapa de la moto, la búsqueda, la ruta, las indicaciones y el
  recálculo salen del mapa de Guatemala que viene en la app (unos 25 MB). **No descarga nada**:
  funciona sin internet y con el iPhone bloqueado, también al desviarse.
- **El mapa de la moto** se dibuja en el teléfono como en el vídeo de muestra: calles con borde
  según su tipo, parques y agua, nombres de las calles y «© OpenStreetMap». Día o noche según el
  tema elegido, siempre (no hay imágenes de otro tema que esperar).
- **Rutas calculadas en el iPhone**: la principal y hasta dos alternativas, con indicaciones en
  español y el nombre de la calle («Gira a la derecha por 12 Calle», «En la rotonda, toma la 3.ª
  salida hacia…»). Rutas largas también (Quetzaltenango, Flores); las que dan un rodeo grande se
  calculan con las carreteras principales de todo el país.
- **Búsqueda sin internet**: ciudades, pueblos, zonas y colonias, calles, gasolineras, hospitales,
  centros comerciales, hoteles, aeropuertos… sin acentos, «6a» = «6», «z10» = «zona 10», otros
  nombres («Xela») y por tipo de lugar («gasolinera» da la más cercana aunque se llame Texaco).
  Cada resultado dice dónde está (zona, municipio, departamento).
- En el iPhone, el aviso del mapa dice «Mapa de Guatemala en el iPhone · sin internet».

### Apple Maps sigue como opción
- **Personalizar > Mapa y navegación**: OpenStreetMap (sin internet) o Apple Maps (lo de la 0.6.5,
  con internet). La vista 3D es solo de Apple Maps.
- Por las condiciones de Apple, en el modo OpenStreetMap no se usa nada de Apple Maps (sus rutas o
  resultados no pueden ir sobre otro mapa). Si se cambia de mapa con una ruta en pantalla, la ruta
  se vuelve a calcular con el mapa nuevo.

### Diagnóstico
- Más > Diagnóstico muestra el mapa elegido, la fecha y el tamaño del mapa de Guatemala y la
  última ruta propia (distancia y tiempo de cálculo).

### Pruebas
- Nuevas pruebas con el mapa completo: búsquedas, rutas largas, maniobras en su cruce, recálculo,
  tiempos de dibujo y de cálculo. El simulador se compila optimizado (como en el iPhone). Ver
  `docs/TEST_RESULTS.md`.

### Licencia de los datos
- Datos © colaboradores de OpenStreetMap, licencia ODbL 1.0. El mapa armado se publica en la
  versión `mapa-guatemala` del repositorio con su origen y su fecha.

## 0.6.5 — Mapa guardado y tema (18 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.6.4`, etiqueta `v0.6.4`, publicación `build-15` y
carpeta `BACKUP_ORIGINAL_0.6.4` con sus huellas SHA-256 (ver `docs/ROLLBACK.md`). No cambian la
conexión Wi-Fi Direct, el vídeo H.264, el protocolo con la moto ni sus indicadores, la navegación,
la música ni la distribución de los modos. Solo cambian el mapa guardado y el tema de la moto.

### Tema claro con el mapa oscuro
- **La moto usa el tema del mapa que se ve.** Con el iPhone bloqueado solo hay imágenes guardadas;
  si la que tocaba era del otro tema (cambio de tema, o el amanecer o el atardecer llegó antes o
  después de lo previsto), salían las tarjetas claras sobre el mapa oscuro. Ahora todo el tablero
  toma el tema de esa imagen hasta que haya imágenes del tema elegido.
- Diagnóstico: «Tema de la moto» dice si se está usando el del mapa guardado.

### El guardado que se quedaba parado (10 de 21 km)
- **Pausa tras los fallos de Apple**: antes, si Apple no entregaba una imagen, se volvía a pedir
  enseguida; si Apple estaba limitando las peticiones, el guardado podía quedarse parado. Ahora se
  espera 2, 4, 8… hasta 60 s y se sigue.
- **El iPhone lo dice**: bajo «Guardando el mapa» aparece «Apple no entregó la última imagen (…).
  Reintento en N s», en vez de parecer parado.
- **Imágenes extra para huecos**: si una imagen llega cubriendo menos de lo previsto, queda un
  hueco que la rejilla ya no volvía a pedir (su punto ya tenía imagen). Ahora se pide una imagen
  justo en el hueco, como mucho dos veces por sitio.
- **No está confirmada la causa** de lo que pasó en tu ruta de 21 km. Se probó la sospecha de las
  curvas cerradas y no era: la rejilla las cubre enteras. Si vuelve a pasar, exporta el informe
  (Más > Diagnóstico > Exportar informe): ahora incluye los fallos seguidos de Apple y las imágenes
  extra para huecos.

### Pruebas
- 208 pruebas automáticas: las 200 de la 0.6.4 y 8 nuevas del mapa guardado (curvas cerradas, hueco
  por una imagen que cubre menos, sin peticiones de más, sin bucles).
- Falta probarlo en la moto: pruebas X e Y de `docs/TESTING.md`.

## 0.6.4 — Acabado premium del reproductor (18 de noviembre de 2026)

Respaldo de la versión anterior: rama `backup/v0.6.3`, etiqueta `v0.6.3`, publicación `build-14`
(el mismo código que la `build-12`) y carpeta `BACKUP_ORIGINAL_0.6.3` con sus huellas SHA-256
(ver `docs/ROLLBACK.md`). No cambian la conexión Wi-Fi Direct, el vídeo H.264, el protocolo con la
moto ni sus indicadores, la navegación, la hora, el modo día/noche ni el mapa guardado. Ningún
módulo cambia de sitio ni de tamaño.

### Botones de la referencia en todos los modos con música
- **Anterior, reproducir/pausar y siguiente**, como en la referencia: iconos de barra y triángulo
  y un **círculo grande** con ❚❚ (sonando) o ▶ (en pausa). Van donde estaba el estado
  («Reproduciendo»), en **Música completa**, **Dividida**, **Música + Avisos** (con y sin ruta),
  las tarjetas de **Nav + Música**, **Completo** y **Personalizado** (compacta y grande) y la zona
  lateral de los diseños por zonas.
- **Proporcionales al sitio**: círculo de 62 px en Música completa, 44 px en las columnas, 40 px en
  Música + Avisos con ruta, 26 px en la tarjeta grande y 22 px en la compacta. Los tres botones
  caben en todos los tamaños.
- **Solo dibujo**: la moto no envía toques ni teclas a la app, así que en la TFT no se pueden
  pulsar. No se tocó el protocolo. La música se sigue controlando con los botones del iPhone
  (Más > Música), que no cambian, o con el intercomunicador.
- **Estado real**: ❚❚ mientras suena y ▶ en pausa, con un fundido corto (0,25 s) al cambiar. Sin
  música se ven apagados.
- De noche, iconos blancos y círculo blanco con el símbolo oscuro; de día, al revés (iconos y
  círculo oscuros), para que se vean sobre el fondo claro.

### Acabado premium
- **Luz de la portada** en el fondo, como en CarPlay: sus colores, difuminados, sobre el degradado
  de la portada, con el resplandor detrás de ella y, de noche, un velo algo más oscuro abajo.
- **Portada** con sombra difuminada y un filo fino que la separa del fondo; las que no son
  cuadradas se ven enteras, sin estirarse.
- **Barra de progreso** con degradado del color de la barra y el punto con halo; en la tarjeta
  compacta, fina al pie, y en la grande con los tiempos a los lados.
- **Tarjeta compacta**: título y artista; debajo, los botones con el nombre del servicio a la
  derecha. **Tarjeta grande**: servicio, título, artista, botones y barra con tiempos.
- **Cambio de canción**: el fondo de cada canción se dibuja una vez y se guarda; al cambiar, se
  funden el anterior y el nuevo sin volver a dibujarlos.
- **Mismo rendimiento que la 0.6.3**, medido en la misma máquina (mediana de 3 pasadas): 17,3 ms
  por fotograma en plena transición (0.6.3: 17,0) y 9,8 ms sin transición (0.6.3: 10,1). La moto
  pide un fotograma cada 100 ms.

### En el iPhone
- Más > Música explica que en la moto los botones se ven pero no se pueden pulsar. El ajuste
  «Nombre del servicio y estado» pasa a llamarse «Nombre del servicio» (el estado lo muestra ahora
  el botón central).

### Pruebas
- 200 pruebas automáticas del panel: las de antes y las nuevas de los botones (en todos los
  sitios, dentro de su tarjeta o zona, sin tocar textos ni la hora, proporciones, estado
  ❚❚/▶, contraste de los iconos ≥ 3:1, apagados sin música, fundido, tarjetas del mismo tamaño
  y portadas que no son cuadradas). Resultados en `docs/TEST_RESULTS.md`.
- Falta verlo en la moto: pruebas U, V y W de `docs/TESTING.md`.

## 0.6.3 — Rediseño premium y correcciones de navegación (18 de noviembre de 2026)

Respaldo de la versión anterior: etiqueta `v0.6.2`, rama `backup/v0.6.2`, publicación
`build-11` y carpeta `BACKUP_ORIGINAL_0.6.2` con sus huellas SHA-256 (ver `docs/ROLLBACK.md`).
No cambian la conexión Wi-Fi Direct, el vídeo H.264, el protocolo con la moto ni sus
indicadores (velocidad, RPM, marcha, combustible y testigos).

### Rediseño premium (referencia 01), sin mover nada
- **Un solo sistema visual** para todas las tarjetas y zonas: vidrio azul oscuro (blanco de día)
  con degradado, borde luminoso más claro arriba, brillo interior, halo azul suave de noche y
  sombra. Iconos en mosaicos con degradado y brillo. Ver `docs/DISENO_0.6.3.md`.
- **Mismas posiciones y tamaños que la 0.6.2** en todos los modos (prueba automática con las
  medidas exactas); la hora sigue fija arriba a la derecha.
- **Maniobra** como en la referencia: mosaico azul con la flecha, distancia en grande y la calle;
  la tarjeta grande añade la instrucción completa y «Luego» con la maniobra siguiente.
- **Datos del viaje** en tres bloques, como en la referencia: **Distancia · Restante · Llegada**,
  cada cifra sobre su nombre, y el avance en el borde de abajo.
- **Hora actual** con un pequeño reloj, para que no se confunda con la de llegada.
- **Avisos**: icono propio por remitente (navegación, moto, iPhone), remitente, título, mensaje y
  «Ahora / 2 min»; la zona de avisos tiene campana y contador, y **sin avisos muestra un estado
  vacío centrado** en vez de la zona en blanco.
- **Mapa**: ruta con resplandor y brillo central, marca de posición nueva (disco de vidrio con la
  flecha azul), destino rojo, brújula de vidrio y el mapa simple en azul oscuro.
- **Música**: el mismo vidrio (sombra y borde, del color de la portada), nombre del servicio con
  su punto de color, punto en la barra de progreso y píldora del estado de vidrio, en todos los
  tamaños.
- Sin botones de reproducción ni de zoom: en la moto no funcionarían (no envía toques ni teclas).
- Los fondos de las tarjetas se dibujan una vez y se reutilizan: menos de 8 ms por fotograma en
  todos los modos en las pruebas.

### Música: el mismo reproductor en todos los modos
- Un solo reproductor en tres formas que comparten fondo (degradado con los colores de la
  portada y un resplandor detrás de ella), portada con sombra, letra, estado y barra:
  - **Música sola**: la pantalla al estilo de CarPlay de la 0.6.2 (sin cambios de medidas).
  - **Dividida** y **Música + Avisos**: columna con la portada arriba, título y artista
    centrados, la píldora «Reproduciendo / En pausa» y la barra con el tiempo transcurrido y la
    duración.
  - **Nav + Música**, **Completo** y zonas bajas: tarjeta con la portada a la izquierda, el
    servicio con el símbolo del estado, título, artista y barra (con tiempos en la tarjeta
    grande). Antes la tarjeta tenía otro diseño.
- Los textos se ajustan al sitio: si no caben, primero se reduce la letra y se quita lo
  secundario; en la tarjeta compacta el título puede pasar a dos líneas (sin el artista). Solo un
  título muy largo termina en «…», nunca cortado por el borde.
- Sin botones: el protocolo de la moto no envía teclas, así que solo se muestran el estado y el
  progreso (la música se controla desde el iPhone o el intercomunicador).
- El fundido al cambiar de canción funciona en todas las formas.

### Navegación: instrucciones compactas en las pantallas compartidas
- **Dividida** y diseños por zonas: la tarjeta del giro es la misma que en el mapa completo
  (**200×96**, antes 426×155 a todo el ancho) y la barra del viaje es más baja. Más mapa a la
  vista (ver `docs/DISENO_0.6.3.md`).
- Respeta el **tamaño** (compacta o grande) y el **lugar** elegidos en el iPhone; en
  Personalización aparecen también para la Dividida.
- Nav + Música, Completo y Nav + Avisos siguen con la tarjeta compacta de la 0.6.2.
- Las etiquetas (SIMULACIÓN, SIN SEÑAL GPS…) van dentro de la zona del mapa, sin tapar la música.

### Mapa con el iPhone bloqueado
- **3 imágenes a la vez** (antes 2) y hasta **800 imágenes / 96 MB** (antes 400 / 64 MB): cabe una
  ruta de unos 140 km con el zoom por defecto (antes unos 70 km).
- Si iOS avisa de poca memoria, se sueltan las imágenes más lejanas durante 2 minutos.
- En Navegación y en la pantalla negra: **«Ruta completa guardada»**, **«Guardando el mapa: X de
  Y km»** o **«Mapa parcial: X de Y km (límite de memoria)»**, con un consejo de qué hacer.
- En la moto, con el iPhone bloqueado y menos de 2 km de mapa guardado: **MAPA GUARDADO: X KM**.
- Informe completo de lo que permite Apple y de las alternativas: `docs/MAPA_IPHONE_BLOQUEADO.md`.

### Hora actual y llegada
- Se mantiene la hora actual fija arriba a la derecha (ahora con su reloj); la llegada va en su
  bloque con la palabra «Llegada». Las pruebas comprueban que ningún texto tapa la hora en ningún
  modo y que la hora de llegada nunca aparece en el sitio de la hora actual.

### Pruebas
- Nuevas pruebas automáticas: textos cortados, montados o sobre la hora en todos los modos (día,
  noche, con y sin ruta y a 640×320), contraste del texto sobre el fondo real, forma del
  reproductor en cada modo, maniobra en cada esquina y tamaño, cobertura del mapa y precarga.

## 0.6.2 — Diseño de la pantalla (17 de noviembre de 2026)

Respaldo de la versión anterior: etiqueta `v0.6.1`, rama `backup/v0.6.1`, publicación
`build-9` y carpeta `BACKUP_ORIGINAL_0.6.1` (ver `docs/ROLLBACK.md`). No cambian la conexión
Wi-Fi Direct, el vídeo H.264 ni el protocolo con la moto.

### Modo 4 · Música completa (al estilo de CarPlay)
- Portada grande a la derecha: 274 px de alto (de 400) con el tamaño normal, 288 en grande
  (antes 267, a la izquierda). Con una ruta activa, 209 px (antes 220), porque abajo va el
  próximo giro.
- Título, artista y álbum centrados a la izquierda; el título en una línea si cabe.
- En lugar de botones, el **estado**: «Reproduciendo» o «En pausa». La pantalla de la moto no es
  táctil para la app y el protocolo no envía teclas, así que unos botones no funcionarían; la
  música se sigue controlando desde el iPhone o el intercomunicador.
- Barra de progreso a todo el ancho con el **tiempo transcurrido y la duración**.
- Fondo con un degradado de los colores de la portada y un resplandor suave detrás de ella.
- **Fundido** corto (menos de medio segundo) al cambiar de canción; la portada de Spotify que
  llega tarde se funde sola. Se puede desactivar con «Animaciones».
- Álbum de Apple Music y de Spotify.

### Modos con mapa: instrucciones compactas
- Tarjeta del próximo giro **un 30 % más pequeña por lado** (200×96; antes 284×136): flecha
  más pequeña, distancia y **nombre de la calle** (la flecha ya dice el giro), con menos margen.
- El centro del mapa, por donde va la ruta, queda libre de tarjetas.
- La tarjeta de música **no cambia de tamaño**. La tarjeta grande de la maniobra sigue igual.

### Hora actual fija
- La hora actual va **siempre arriba a la derecha**, en todos los modos, de día y de noche, con
  y sin ruta.
- La barra de viaje dice **«Llegada 7:22 p.m. | 18 min | 7.4 km»**: la llegada con su nombre y
  el tiempo y la distancia separados. Sin ruta ya no muestra ninguna hora.
- En las pantallas por zonas, lo que cae debajo de la hora se aparta (la brújula baja, la
  cabecera de la música se acorta).

## 0.6.1 — Estabilidad y navegación premium (17 de noviembre de 2026)

Respaldo de la versión anterior: etiqueta `v0.6.0`, rama `backup/v0.6.0`, publicación
`build-8` y carpeta `BACKUP_ORIGINAL_0.6.0` (ver `docs/ROLLBACK.md`).

### Mapa con el iPhone bloqueado
- Se guarda la **ruta entera por delante** (hasta el límite de memoria), en paralelo al mapa en
  vivo. Antes solo avanzaba cuando el mapa en vivo estaba quieto, con un máximo de ~8 km.
- Una imagen más **después de cada giro**, orientada a la calle nueva.
- Los tramos por los que se pasará de noche se guardan **ya en oscuro**.
- Al **recalcular** se conservan las imágenes que siguen sirviendo (antes se borraban todas) y
  no se vuelve a pedir lo que ya cubren.
- Las imágenes se guardan en puntos fijos de la ruta: cada imagen nueva amplía el mapa por
  delante (en el simulador, 4,7 km seguidos en 60 s; antes 0,8 km con casi las mismas imágenes).
- Con el iPhone bloqueado se siguen calculando el tema (día/noche), el avance y la cobertura.
- En rectas largas la línea de la ruta vuelve a verse por delante de la moto sobre el mapa
  guardado (fallaba desde la 0.5).
- Peticiones atascadas canceladas y repetidas; imágenes que llegan tarde, descartadas.
- **Cobertura** visible en Navegación: "Guardando el mapa…" / "Mapa guardado: X de Y km".
- **Pantalla negra**: la app sigue al frente con brillo mínimo y el mapa sigue en vivo.

### Diagnóstico
- **Más > Diagnóstico**: moto, vídeo, GPS, mapa guardado, segundo plano, memoria, batería,
  temperatura, red, tema, música, proveedor y errores recientes.
- Exportar o copiar el informe (sin contraseñas, permisos de Spotify ni Client ID; posición
  redondeada).
- Línea `[DIAG]` en el registro cada 10 s durante la ruta o el enlace; `[RED]` con los cambios
  de red.

### Spotify y Apple Music
- Una portada que llega tarde ya no se queda con otra canción ni reescribe sus datos.
- Al elegir Spotify se muestra enseguida lo que suena; al elegir Apple Music, también.
- Los fallos de pausa, siguiente y anterior quedan en el registro.

### Navegación
- Waze, Google Maps y Mapas de Apple solo se marcan activos si iOS confirma que se abrieron.
- Recálculo: registro con el estado de la app, reintento a los 20 s y aviso de a cuánto está la
  ruta si no llega.
- Reconexión con la moto sin límite (uno cada 10 s después de los 10 primeros avisos) y con la
  IP actualizada si el Wi-Fi cambió.
- Tarjetas compactas más pequeñas (maniobra 284×136, música 250×84, viaje 400×46).

### Pruebas y compilación
- Pruebas nuevas del mapa guardado (ruta de 15 km), de la elección de imagen y de las portadas.
- Prueba en el simulador con la app en segundo plano.
- Compilación en macOS Intel en GitHub (los equipos arm64 no arrancaban).

## 0.6.0 — Navegación y multimedia
Proveedor de navegación (CFMoto Link, Mapas de Apple, Google Maps, Waze), día y noche
automáticos por el sol, colores de la portada, modos 1–5 con pantalla dividida,
Personalización del tablero.

## 0.5.0 — Mapa premium
Imagen completa de 800×400, mapa de calles de Apple Maps en la TFT, 3D, tráfico, tarjetas
flotantes, Spotify con su SDK oficial.

## 0.4.0 — Smart Dashboard
Panel modular con modos, perfiles y avisos.

## 0.1 a 0.3
Conexión con la moto, duplicar pantalla y navegación propia en la TFT.
