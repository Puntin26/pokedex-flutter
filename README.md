# Pokedex Flutter

Avance del proyecto de ICC-451-T Desarrollo de Aplicaciones Moviles, PUCMM. La app consulta PokeAPI por GraphQL y guarda el catalogo en SQLite para usarlo sin Internet, incluso despues de cerrar y abrir la aplicacion.

El catalogo muestra nombre, numero nacional, imagen y tipos. Incluye estados de carga, vacio y error con Reintentar, ademas de un indicador global de conectividad.

## Instalacion y ejecucion

Se utilizo Flutter 3.50.0 con Dart 3.14.0. Se necesita Android Studio, Android SDK con licencias aceptadas y un emulador o dispositivo con depuracion USB. La compilacion Android usa SDK 36 y NDK 28.2.13676358. Para iOS se necesita macOS y Xcode, esa plataforma no se ha verificado.

Abrir en Android Studio la carpeta que contiene `pubspec.yaml`, configurar el SDK Flutter y ejecutar desde esa carpeta:

```powershell
flutter doctor -v
flutter pub get
flutter devices
flutter run -d <id-del-dispositivo>
```

La primera instalacion requiere Internet para descargar dependencias. Si se cambian las tablas, regenerar Drift con `dart run build_runner build`. El archivo generado `app_database.g.dart` no se edita a mano.

## Tecnologias

- Flutter y Dart: plataforma y lenguaje del proyecto, `material_ui` aporta los componentes visuales.
- Riverpod: comparte dependencias y observa el estado de la pantalla.
- Drift y drift_flutter: SQLite con relaciones, transacciones y consultas que emiten cambios.
- graphql: ejecuta consultas remotas sin conectar los widgets directamente a GraphQL.
- connectivity_plus: detecta cambios de red, se complementa con una consulta al servicio.
- share_plus: abre la hoja de compartir del sistema desde el detalle (RF-DET-10) y comparte la Pokemon Card como imagen PNG (RF-COM-01). Se eligio porque es el plugin oficial de la comunidad Flutter (Flutter Favorite) para Android e iOS; implementarlo a mano exigiria codigo nativo por plataforma.
- path_provider: da el directorio de soporte de la app donde se guardan las imagenes para verlas offline (OF-08, PS-08). Es el plugin oficial del equipo de Flutter y ya llegaba como dependencia de drift_flutter; obtener esa ruta a mano exigiria codigo nativo por plataforma.
- flutter_localizations e intl: textos en espanol e ingles desde archivos ARB (`lib/l10n/`), obligatorio para la trivia (RF-TRV-06) y aplicado a toda la app (RF-COM-05). Son el mecanismo oficial de Flutter (`flutter gen-l10n`); intl formatea los textos con parametros.
- drift_dev y build_runner: generan el codigo de la base. flutter_test y flutter_lints: pruebas y analisis.

Las versiones estan fijadas en `pubspec.lock`.

## Arquitectura y datos locales

El codigo se organiza por funcionalidades y capas:

```text
lib/app/                 Configuracion e inyeccion de dependencias
lib/core/                Base de datos, red y conectividad
lib/features/pokemon/    presentation, domain y data
lib/features/favorites/  Dominio y repositorio local, pantalla pendiente
test/                    Pruebas automatizadas
Documentacion/           Decision de arquitectura (ADR)
```

`presentation` muestra el estado, `domain` define entidades y contratos en Dart puro, y `data` implementa el acceso a datos. La UI observa SQLite mediante el repositorio y Riverpod. Las respuestas GraphQL solo actualizan la base local.

La base `pokedex.sqlite` esta en el **esquema version 2** y sigue el modelo conceptual del enunciado (Diagrama 6). Las claves del catalogo son los IDs de PokeAPI, asi cada registro se identifica igual entre sincronizaciones y se actualiza por upsert sin duplicarse (PS-05, PS-06).

| Grupo | Tablas | Claves y relaciones |
|---|---|---|
| Catalogo | `pokemon`, `type`, `pokemon_type` | `pokemon.id`; `pokemon.species_id` → `species`; tipo por Pokemon con clave (pokemon, tipo) y posicion unica |
| Especies | `generation`, `species`, `egg_group`, `species_egg_group`, `evolution` | Evoluciones y egg groups son de la especie; varias filas desde la misma especie son ramas. Las formas (Alola, Galar...) son varios `pokemon` con la misma especie e `is_default = false` |
| Detalle | `stat`, `pokemon_stat`, `ability`, `pokemon_ability`, `move`, `pokemon_move`, `type_efficacy` | Claves compuestas; `pokemon_move` por (pokemon, movimiento, version group, metodo); `type_efficacy` guarda el multiplicador 0/50/100/200 de PokeAPI |
| Usuario | `favorite`, `trivia_result`, `trivia_answer`, `achievement`, `app_setting` | Solo locales; la sincronizacion del catalogo nunca los escribe (PS-11) |
| Sistema | `sync_metadata`, `image_cache` | Estado de sync por recurso; imagenes en disco con tamano y ultimo acceso para limpieza LRU (PS-08) |

Las tablas hijas del catalogo se borran en cascada con su Pokemon; las de usuario no, para no perder datos. Hay restricciones `check` (valores no negativos, posiciones validas, multiplicadores permitidos) y llaves foraneas activas. Los indices cubren lo que el catalogo filtra y ordena: numero nacional, nombre, total de estadisticas, tipo (`pokemon_type(type_id)`), generacion de la especie, movimientos por version y metodo, ranking de trivia y orden LRU de imagenes (RNF-REN-02).

La migracion v1 → v2 solo agrega tablas, columnas nulas o con valor por defecto e indices, asi el catalogo, los favoritos y el progreso de sync se conservan. Las columnas nuevas quedan nulas hasta la siguiente sincronizacion. Cada version tiene su copia en `drift_schemas/` y `test/migration_test.dart` comprueba que una base v1 con datos migra a un esquema identico al de una instalacion nueva.

## GraphQL y sincronizacion

Se consulta `https://graphql.pokeapi.co/v1beta2` con `noCache`, paginas de 100 registros ordenados por ID y timeout de 30 segundos. Se solicitan identidad, numero nacional, tipos, URLs de imagen y total. `limit` indica cuantos registros pedir, `offset`, cuantos saltar.

`PokemonSyncCoordinator` conecta `fetchPage()` con la validacion del DTO, el mapeo a dominio y `savePage()`. Cada pagina y su progreso se guardan en una transaccion con upsert: actualizar un ID existente no crea duplicados ni modifica favoritos. SQLite emite el cambio y la UI lo muestra mientras continua la descarga.

La primera carga intenta descargar todo el catalogo sin bloquear la pantalla. El offset avanza por la cantidad guardada y termina al alcanzar el total. Una descarga incompleta reanuda el progreso confirmado, una completa comienza desde cero al actualizar. Reintentar permite recuperarse de un fallo y solicita reinicio si la respuesta era invalida.

La instancia compartida del coordinador evita descargas simultaneas y libera el bloqueo en `finally`. Una respuesta fallida o incompleta no se guarda, si falla la transaccion, se revierte la pagina. Los datos anteriores se conservan. La paginacion por offset no garantiza una version fija del servidor y no elimina registros locales ausentes del remoto.

## Trivia

"¿Quien es este Pokemon?" usa solo datos locales (OF-09): las preguntas salen de los Pokemon guardados en SQLite cuya imagen ya esta en el dispositivo (forma por defecto). Cada partida tiene 10 preguntas sin repetir respuesta, con 4 nombres a elegir. Se muestra la silueta negra del Pokemon y, al responder, la imagen a color con la respuesta correcta marcada. Hay 15 segundos por pregunta; un acierto vale 10 puntos mas 1 por cada segundo que sobra (maximo 25), y fallar o quedarse sin tiempo vale 0 (RF-TRV-01, RF-TRV-02).

Al terminar, la partida se guarda sola en `trivia_result` con sus 10 respuestas en `trivia_answer` (acierto y tiempo de respuesta), en una sola transaccion. El ranking local muestra las 10 mejores partidas (mas puntos; si empatan, la mas antigua) en la pantalla de inicio y en la de resultado, marcando la recien jugada (RF-TRV-03). La sincronizacion del catalogo nunca toca estas tablas.

Logros (RF-TRV-04), con estos umbrales definidos por el equipo:

| Logro | Umbral |
|---|---|
| Primera partida | Terminar 1 partida |
| Entrenador constante | Terminar 10 partidas |
| Maestro de la trivia | Terminar 50 partidas |
| Cien puntos | 100 puntos o mas en una partida |
| Partida perfecta | 10 aciertos seguidos (toda la partida) |

Se evaluan al guardar cada partida, en la misma transaccion, y se guardan una sola vez en `achievement` con su fecha. Al terminar aparece un aviso animado por cada logro nuevo; la pantalla de inicio de la trivia lista todos, los bloqueados con candado y su umbral. Los umbrales viven en `lib/features/trivia/domain/achievement.dart`. Umbral (RF-TRV-05): hacen falta al menos 20 Pokemon con imagen guardada; con menos, las opciones se repetirian demasiado y la app explica cuantos faltan (se guardan al verlos en el catalogo).

## Tema y colores

Tema Material 3 claro y oscuro generado desde el rojo de la app (RF-COM-06). Sigue al sistema y el boton de tema del catalogo permite fijar Claro u Oscuro; la eleccion se guarda en `app_setting`. Cada tipo tiene un color propio: los chips de tipo y el detalle y la Pokemon Card de cada Pokemon se tinen con el color de su tipo principal (RF-CAT-07). Los colores salen de `ColorScheme.fromSeed`, y una prueba verifica que todos los chips cumplen contraste 4.5:1 en ambos temas (RNF-ACC-02). El color nunca va solo: el chip siempre lleva el nombre del tipo.

## Pantallas de distintos tamanos

En telefonos el catalogo y los favoritos muestran una tarjeta por fila; en pantallas anchas, columnas de unos 360 dp (hasta 4). Es una lista perezosa de filas, no una cuadricula de alto fijo, para que cada fila crezca con el texto al 200 % (RF-CAT-06, RNF-ACC-04). El detalle y la trivia limitan su ancho y se centran en pantallas anchas.

## Accesibilidad

`test/accessibility_test.dart` audita automaticamente catalogo, favoritos, trivia (inicio, pregunta y respuesta revelada), detalle y Pokemon Card, en tema claro y oscuro, con las guias de `flutter_test`: areas tactiles de 48x48 dp (RNF-ACC-03), etiqueta en todo lo que se puede tocar (RNF-ACC-01) y contraste de texto WCAG AA medido sobre la imagen renderizada (RNF-ACC-02). Dos controles negativos comprueban que la auditoria si detecta un boton pequeno sin etiqueta y un texto con poco contraste. Otra prueba recorre todas las pantallas principales con texto al 200 % en una pantalla de 360 dp sin desbordes (RNF-ACC-04). El estado nunca depende solo del color: el indicador usa texto e icono, los favoritos cambian de forma (lleno/contorno), la trivia marca con iconos y los chips llevan el nombre del tipo (RNF-ACC-05). La silueta de la trivia no revela el nombre al lector de pantalla.

## Idiomas

La app esta en espanol e ingles. Sigue el idioma del sistema; si no es ninguno de los dos, usa espanol. El boton de idioma del catalogo permite elegir Espanol, English o el del sistema, y la eleccion se guarda en `app_setting` (sobrevive al reinicio).

Los textos viven en `lib/l10n/app_es.arb` (plantilla) y `app_en.arb`; `flutter gen-l10n` genera `app_localizations*.dart`, que no se edita a mano. Los nombres de los tipos se traducen; los de Pokemon, habilidades, movimientos y egg groups se muestran como los da PokeAPI. Los errores de sincronizacion se muestran segun su tipo (sin red, timeout, servicio caido...), traducidos; el texto interno de `SyncFailure` queda para la consola.

## Conectividad e imagenes

El indicador usa texto e icono: Online, Offline o Servicio no disponible, al iniciar muestra Comprobando conexion. Tener Wi-Fi no basta: se consulta `__typename` en GraphQL, sin cache y con timeout de 5 segundos. Se comprueba al iniciar, cambiar la red, volver a la app y cada 30 segundos.

El monitor solo comprueba el servicio. La sincronizacion ocurre al abrir la app y al reintentar, no automaticamente al reconectar. Online tampoco significa que el catalogo ya este actualizado.

Imagenes (PS-08): cada artwork que se muestra en el catalogo o el detalle se descarga una vez y se guarda como archivo en el directorio de soporte de la app (`images/`), registrado en la tabla `image_cache` con su tamano y ultimo uso. Despues se lee del disco, tambien offline y tras reiniciar. El limite es 150 MB; al pasarlo se borran las imagenes usadas hace mas tiempo (LRU), fila y archivo. Si una imagen no esta guardada y no se puede bajar, aparece Sin imagen. Detalle en `Documentacion/ADR-003 - Imagenes offline.md`.

## Verificacion

```powershell
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
flutter build apk --debug
```

El 15 de noviembre de 2026 se verificaron formato, analisis sin problemas, 69 pruebas aprobadas y APK Android debug correcto. Se comprobaron primera carga online/offline, reinicio sin Internet y fallo del servicio sin perder el catalogo. Las pruebas automatizadas cubren tambien reanudacion, rollback, concurrencia y tres sincronizaciones sin duplicados ni perdida de favoritos.

Para simular el servicio inaccesible con red activa (PA-08), en una compilacion debug basta con **mantener presionado el indicador de conexion**: aparece "Simulacion: API caida", las peticiones GraphQL van a `https://127.0.0.1:1`, el indicador pasa a Servicio no disponible y la consola muestra cada reintento con su espera (`[sync] ... reintento 1/5 en 2xxx ms`). Otra pulsacion larga la apaga; la app detecta la recuperacion y sincroniza sola. En release el gesto no existe.

Alternativa sin el gesto, recompilando con el endpoint roto:

```powershell
flutter build apk --debug --dart-define=POKEAPI_ENDPOINT=https://127.0.0.1:1
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Cerrar y abrir la app: debe conservar el catalogo y mostrar Servicio no disponible. Para restaurarla, compilar sin `--dart-define`, reinstalar con `-r` y reabrir, sin desinstalar ni borrar datos.

## Limites y documentacion

Quedan pendientes detalle, pantalla de favoritos, busqueda, filtros y trivia. Favoritos ya tiene persistencia y repositorio probados. Tambien falta la cache de imagenes en disco. La sincronizacion ya reintenta con backoff, se dispara sola al reconectar y cada 15 minutos, y el indicador muestra Sincronizando, la procedencia y la fecha de los datos. No se agregaron funcionalidades complementarias.

Las decisiones principales estan en [ADR-001](<Documentacion/ADR-001 - Fuente local observable.md>) (SQLite como fuente del catalogo) y [ADR-002](<Documentacion/ADR-002 - Politica de sincronizacion y reintentos.md>) (sincronizacion, reintentos, vigencia y deteccion de alteraciones).

El proyecto sigue los enunciados del avance y del proyecto final. Referencias: [Flutter](https://docs.flutter.dev/), [Drift](https://drift.simonbinder.eu/), [Riverpod](https://riverpod.dev/) y [PokeAPI GraphQL](https://pokeapi.co/docs/graphql).

Integrantes: Ian Alvarez y Willian Li Liang.

Se uso la plantilla oficial de Flutter y asistencia de Codex en codigo, pruebas y documentacion.
