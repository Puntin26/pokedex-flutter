# Pokedex Flutter

Proyecto final de ICC-451-T Desarrollo de Aplicaciones Moviles, PUCMM. Integrantes: **Ian Alvarez** y **Willian Li Liang**.

## 1. Descripcion del proyecto

Pokedex para Android que consulta [PokeAPI](https://pokeapi.co/docs/graphql) por GraphQL y funciona **Offline-First**: todo lo que se ve sale de una base SQLite local, y la red solo sirve para llenarla y actualizarla. La app se usa igual sin Internet, tambien despues de cerrarla y volver a abrirla.

Funcionalidades:

- **Catalogo** con nombre, numero, imagen y tipos; busqueda por nombre, filtros por tipo, generacion y habilidad, y orden por numero, nombre o total base. La consulta se recuerda entre sesiones.
- **Detalle** con estadisticas, habilidades (con la oculta), debilidades y resistencias, evoluciones, movimientos por juego y metodo, datos fisicos, formas alternativas, version shiny y compartir.
- **Favoritos** que funcionan sin conexion.
- **Trivia "¿Quien es este Pokemon?"** con silueta, 15 s por pregunta, puntaje, ranking local y logros, todo offline.
- **Pokemon Card** compartible como imagen.
- **Indicador global** de conexion (Online, Offline, Servicio no disponible, Sincronizando) con la procedencia y la fecha de los datos.
- Espanol e ingles, tema claro y oscuro, colores por tipo, diseno responsivo y accesibilidad auditada.

## 2. Requisitos de ejecucion

- Flutter **3.50.0** con Dart **3.14** (`flutter --version`).
- Android Studio con Android SDK 36 (licencias aceptadas) y NDK 28.2.13676358.
- Emulador o telefono Android con depuracion USB.
- Internet en la primera ejecucion para descargar el catalogo; despues no es necesario.

iOS no se ha verificado (requiere macOS y Xcode).

## 3. Instalacion

Desde la carpeta que contiene `pubspec.yaml`:

```powershell
flutter doctor -v
flutter pub get
flutter devices
flutter run -d <id-del-dispositivo>
```

`flutter pub get` tambien genera los textos traducidos (`lib/l10n/app_localizations*.dart`). Si se cambian las tablas hay que regenerar Drift con `dart run build_runner build --delete-conflicting-outputs`. Los archivos generados no se editan a mano.

> En Windows, si la ruta del proyecto tiene caracteres no ASCII, `android/gradle.properties` ya incluye `android.overridePathCheck=true` para que Gradle compile.

## 4. Tecnologias y justificacion

| Dependencia | Para que | Por que esta y no otra |
|---|---|---|
| Flutter / Dart, `material_ui` | Plataforma y componentes Material 3 | Requisito del curso. `material_ui` es la biblioteca Material de Flutter 3.47+ |
| `flutter_riverpod` | Inyeccion de dependencias y estado observable | Providers sobreescribibles en pruebas y `Stream`/`Future` integrados con la UI ([ADR-004](<Documentacion/ADR-004 - Estado con Riverpod.md>)) |
| `drift`, `drift_flutter` | SQLite con tipos, transacciones, migraciones y consultas `.watch()` | La UI observa la base y se actualiza sola; las migraciones se prueban con esquemas guardados ([ADR-001](<Documentacion/ADR-001 - Fuente local observable.md>)) |
| `graphql` | Cliente GraphQL para PokeAPI | Consultas con variables, politica `noCache` y errores tipados; los widgets no lo usan directamente |
| `connectivity_plus` | Avisa cuando cambia la red | Plugin oficial; se complementa con una consulta real al servicio, porque tener Wi-Fi no garantiza que PokeAPI responda |
| `path_provider` | Carpeta de soporte de la app para guardar imagenes | Plugin oficial del equipo de Flutter; ya llegaba como dependencia de `drift_flutter` ([ADR-003](<Documentacion/ADR-003 - Imagenes offline.md>)) |
| `share_plus` | Compartir texto y la Pokemon Card como PNG | Plugin de la comunidad Flutter (Flutter Favorite); hacerlo a mano exige codigo nativo |
| `flutter_localizations`, `intl` | Textos en espanol e ingles desde archivos ARB | Mecanismo oficial de Flutter (`gen-l10n`) |
| `drift_dev`, `build_runner` | Generan el codigo de la base | Herramientas de Drift |
| `flutter_test`, `flutter_lints` | Pruebas y analisis estatico | Las del SDK |

Las versiones exactas estan fijadas en `pubspec.lock`.

## 5. Arquitectura

Capas por funcionalidad, con dependencias hacia el dominio:

- **`presentation/`**: widgets y controladores de Riverpod. Solo hablan con contratos del dominio.
- **`domain/`**: entidades, contratos de repositorio y reglas (generador de trivia, logros, efectividad de tipos). Dart puro: no importa Flutter, Drift, GraphQL ni Riverpod.
- **`data/`**: implementaciones con Drift y GraphQL, DTOs que validan las respuestas, mapeadores y coordinadores de sincronizacion. Convierte los errores de infraestructura en `SyncFailure`.
- **`core/`**: lo transversal (base de datos, cliente GraphQL, conectividad, imagenes, politica de reintentos).
- **`app/`**: composicion. Los providers que crean cada dependencia viven aqui, y las pruebas los sobreescriben con versiones falsas.

Dos reglas sostienen el Offline-First:

1. **La UI solo lee SQLite**, a traves de repositorios que exponen `Stream` (`.watch()` de Drift).
2. **GraphQL solo escribe en SQLite**: respuesta → DTO validado → dominio → transaccion. La pantalla se entera por el `Stream`, no por la respuesta de red.

Recorrido de un dato: `GraphqlPokemonSource` → `PokemonPageDto` → `PokemonSyncCoordinator` → `LocalPokemonRepository.savePage` (transaccion) → Drift `.watch()` → provider → widget.

Diagramas de arquitectura, modelo de datos y flujo de sincronizacion: [Documentacion/Diagramas.md](<Documentacion/Diagramas.md>).

## 6. Estructura del proyecto

```text
lib/
  app/                    Composicion: providers, tema, idioma, barra inferior, indicador
  core/
    connectivity/         Monitor de conexion (red + consulta al servicio)
    database/             Tablas Drift, migraciones, metadatos de sync, preferencias
    domain/               SyncFailure, SyncActivity, metadatos y contratos comunes
    images/               Almacen de imagenes en disco con limite LRU
    network/              Cliente GraphQL, probe del servicio, descarga de imagenes
    sync/                 Politica de reintentos y scheduler
  features/
    pokemon/              Catalogo, detalle y Pokemon Card (domain, data, presentation)
    favorites/            Favoritos (domain, data, presentation)
    trivia/               Trivia, ranking y logros (domain, data, presentation)
  l10n/                   Textos es/en (ARB) y codigo generado
test/                     Pruebas automatizadas (fakes en test/support/)
tool/                     Prueba contra PokeAPI real (requiere Internet)
drift_schemas/            Esquema de cada version de la base para probar migraciones
Documentacion/            ADRs y diagramas
```

## 7. Estrategia Offline-First

- **Fuente de verdad local.** Catalogo, detalle, favoritos, trivia y preferencias se leen de SQLite. Al abrir la app la pantalla se pinta de inmediato con lo guardado (o con un estado vacio util) y la sincronizacion corre en segundo plano sin bloquearla.
- **Nunca perder datos validos.** Una respuesta fallida, parcial o invalida no borra ni sobrescribe nada: cada pagina se guarda en una transaccion que se revierte entera si algo falla.
- **Datos del usuario intocables.** Favoritos, partidas, logros y preferencias viven en tablas propias que la sincronizacion nunca escribe.
- **Imagenes offline.** Cada imagen mostrada se guarda en disco (limite de 150 MB, limpieza LRU) y se lee de ahi sin conexion; si falta, se muestra un respaldo "Sin imagen".
- **Estados explicitos.** Cada pantalla tiene carga, datos, vacio y error con "Reintentar". Con el catalogo incompleto se avisa "Catalogo parcial: X de Y".
- **Trivia offline.** Usa solo Pokemon guardados con imagen local; con menos de 20 explica cuantos faltan.

## 8. GraphQL y paginacion

- Endpoint `https://graphql.pokeapi.co/v1beta2`, politica `noCache` (la cache es SQLite) y timeout de 30 s (5 s para la consulta de disponibilidad).
- **Catalogo**: paginas de 100 registros ordenados por ID con `limit`/`offset`. Se piden solo los campos que se muestran o filtran: identidad, numero, tipos, imagen, generacion, estadisticas para el total, habilidades y el total de registros.
- **Detalle**: una consulta por Pokemon al abrirlo (estadisticas, habilidades con efecto, movimientos por juego y metodo, cadena evolutiva, egg groups, formas y sprites shiny). La tabla de efectividad de tipos se descarga una vez y se guarda.
- Cada respuesta pasa por un DTO que valida tipos y campos obligatorios; una respuesta invalida se rechaza sin tocar la base.
- La paginacion por offset no garantiza una version fija del servidor entre paginas. Por eso cada sincronizacion completa recorre todas las paginas y sobrescribe por upsert.

## 9. Estrategia de sincronizacion

Detalle completo en [ADR-002](<Documentacion/ADR-002 - Politica de sincronizacion y reintentos.md>).

- **Cuando**: al abrir la app, al recuperar el servicio (de Offline o Servicio no disponible a Online) y cada 15 minutos mientras esta Online. El detalle de un Pokemon se descarga al abrirlo.
- **Una a la vez**: un bloqueo compartido une los disparos simultaneos en una sola descarga.
- **Reintentos**: backoff exponencial de 2, 4, 8, 16 y 32 s con jitter, maximo 5, solo para fallos temporales (timeout, red, servicio caido, limite de solicitudes). Cada intento se escribe en consola.
- **Reanudacion**: el progreso (`offset`) se guarda con cada pagina en `sync_metadata`; una descarga interrumpida sigue desde la ultima pagina confirmada.
- **Vigencia**: el catalogo se considera desactualizado si su ultima sincronizacion completa tiene mas de 24 h; el indicador lo muestra.
- **En conflicto gana PokeAPI (OF-19)**: cada sincronizacion sobrescribe el catalogo completo por upsert, asi que cualquier alteracion local de nombre, imagen o tipos vuelve al valor remoto en la siguiente (PS-12). El detalle se restaura igual al abrirlo con conexion.
- **Sin duplicados**: las claves son los IDs de PokeAPI y se usa upsert, nunca `insertOrReplace`; tres sincronizaciones seguidas dejan los mismos conteos.

## 10. Persistencia local

Base `pokedex.sqlite` (Drift), **esquema version 3**. Las claves del catalogo son los IDs de PokeAPI.

| Grupo | Tablas | Claves y relaciones |
|---|---|---|
| Catalogo | `pokemon`, `type`, `pokemon_type` | `pokemon.id`; tipo por Pokemon con clave (pokemon, tipo) y posicion unica |
| Especies | `generation`, `species`, `egg_group`, `species_egg_group`, `evolution` | Las formas (Alola, Galar...) son varios `pokemon` con la misma especie e `is_default = false` |
| Detalle | `stat`, `pokemon_stat`, `ability`, `pokemon_ability`, `move`, `version_group`, `pokemon_move`, `type_efficacy` | Claves compuestas; `pokemon_move` por (pokemon, movimiento, version group, metodo) |
| Usuario | `favorite`, `trivia_result`, `trivia_answer`, `achievement`, `app_setting` | Solo locales; la sincronizacion nunca los escribe |
| Sistema | `sync_metadata`, `image_cache` | Progreso y estado de sync por recurso; imagenes en disco con tamano y ultimo uso |

- Restricciones en la tabla: `check` (valores no negativos, posiciones y multiplicadores validos), `unique` y llaves foraneas activas. Las tablas hijas del catalogo se borran en cascada con su Pokemon; las de usuario no.
- Indices en lo que se filtra y ordena seguido: numero, nombre, total base, tipo, generacion, movimientos por juego y orden LRU de imagenes.
- **Migraciones paso a paso** (v1 → v2 → v3) que conservan catalogo, favoritos y progreso. Cada version esta en `drift_schemas/` y `test/migration_test.dart` comprueba que una base vieja con datos migra a un esquema identico al de una instalacion nueva.

Modelo de datos en diagrama: [Documentacion/Diagramas.md](<Documentacion/Diagramas.md#modelo-de-datos-local>).

## 11. Gestion de conectividad

- **Tres estados de conexion**: Online, Offline y Servicio no disponible (al iniciar, "Comprobando conexion..."). Tener red no basta: se consulta `__typename` en GraphQL sin cache y con timeout de 5 s. Se comprueba al iniciar, al cambiar la red, al volver a la app y cada 30 s.
- **Actividad de sincronizacion separada** de la conexion: el icono de "Sincronizando" o "Reintentando" se superpone al estado.
- **Segunda linea**: "Datos locales" o "Datos remotos", con la hora de la ultima actualizacion y "desactualizado" si corresponde.
- Un cambio de estado se muestra solo si dura 1,5 s, para no parpadear. Texto, icono y `Semantics`: no depende del color.
- **Simular API caida (PA-08)**: en una compilacion debug, una pulsacion larga en el indicador manda las peticiones a `https://127.0.0.1:1` y muestra "Simulacion: API caida"; la consola registra cada reintento. Otra pulsacion larga lo apaga y la app se recupera sola. En release el gesto no existe.

## 12. Funcionalidades adicionales implementadas

| Requisito | Funcionalidad |
|---|---|
| RF-COM-01 | Pokemon Card generada desde el detalle y compartida como PNG a 3x |
| RF-COM-02 | Animacion Hero de la imagen al abrir el detalle |
| RF-COM-03 | Corazon de favoritos animado (respeta "reducir animaciones") |
| RF-COM-05 | Espanol e ingles en toda la app, con selector guardado; respaldo en espanol |
| RF-COM-06 | Tema claro y oscuro con selector guardado |
| RF-CAT-07 | Detalle, chips y Pokemon Card con el color del tipo principal |
| RF-FIL-02 | Filtro por habilidad con autocompletado |
| RF-TRV-04 | Logros con aviso animado (umbrales abajo) |

**Trivia.** Cada partida tiene 10 preguntas sin repetir respuesta y 4 opciones. Un acierto vale 10 puntos mas 1 por segundo sobrante (maximo 25); fallar o agotar el tiempo vale 0. La partida se guarda sola, con sus respuestas, en una transaccion, y el ranking muestra las 10 mejores. Umbral para jugar (RF-TRV-05): 20 Pokemon con imagen guardada.

| Logro | Umbral |
|---|---|
| Primera partida | Terminar 1 partida |
| Entrenador constante | Terminar 10 partidas |
| Maestro de la trivia | Terminar 50 partidas |
| Cien puntos | 100 puntos o mas en una partida |
| Partida perfecta | 10 aciertos seguidos |

**Accesibilidad.** `test/accessibility_test.dart` audita catalogo, favoritos, trivia, detalle y Pokemon Card en ambos temas: areas tactiles de 48 dp, etiquetas en todo lo tocable y contraste AA medido sobre la imagen renderizada. Dos controles negativos prueban que la auditoria detecta fallas. Otra prueba recorre todas las pantallas con texto al 200 % en 360 dp. El estado nunca depende solo del color.

**Diseno responsivo.** Una columna de tarjetas en telefonos y hasta 4 en pantallas anchas (lista perezosa de filas que crecen con el texto). Detalle y trivia limitan su ancho.

## 13. Limitaciones conocidas

- La paginacion por offset no elimina registros locales que PokeAPI haya borrado; solo agrega y actualiza.
- Solo se guardan las imagenes que se han visto con conexion; un Pokemon nunca visto online se muestra offline con el respaldo.
- Los nombres de Pokemon, habilidades, movimientos y egg groups se muestran como los da PokeAPI (en ingles); los tipos si se traducen.
- La sincronizacion corre mientras la app esta abierta; no hay sincronizacion en segundo plano con la app cerrada.
- El temporizador de la trivia sigue corriendo si se cambia de pestana en medio de una pregunta.
- La tabla `trivia_result` no tiene indice por puntaje: crece una fila por partida y el costo de ordenarla es despreciable.
- No se implementaron el mapa de regiones (RF-COM-07, recomendado) ni el onboarding (RF-COM-08, opcional).
- iOS no se ha verificado.

## Verificacion

```powershell
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test                                  # 337 pruebas
flutter build apk --debug
flutter test tool/pokeapi_smoke_test.dart     # contra PokeAPI real, requiere Internet
```

Las pruebas usan SQLite en memoria y fuentes remotas falsas; ninguna sale a Internet. Cubren reanudacion, rollback, concurrencia, backoff con reloj falso, tres sincronizaciones sin duplicados, migraciones, cada estado del indicador, cada pantalla en sus estados, persistencia tras reiniciar, i18n y accesibilidad.

## Documentacion

- [ADR-001](<Documentacion/ADR-001 - Fuente local observable.md>): SQLite como fuente observable.
- [ADR-002](<Documentacion/ADR-002 - Politica de sincronizacion y reintentos.md>): sincronizacion, reintentos, vigencia y deteccion de alteraciones.
- [ADR-003](<Documentacion/ADR-003 - Imagenes offline.md>): imagenes en disco con limite LRU.
- [ADR-004](<Documentacion/ADR-004 - Estado con Riverpod.md>): estado e inyeccion con Riverpod.
- [Diagramas](<Documentacion/Diagramas.md>): arquitectura, modelo de datos y flujo de sincronizacion.

Referencias: [Flutter](https://docs.flutter.dev/), [Drift](https://drift.simonbinder.eu/), [Riverpod](https://riverpod.dev/), [PokeAPI GraphQL](https://pokeapi.co/docs/graphql).

## Declaracion de uso de IA

Se usaron asistentes de IA (Codex de OpenAI y Claude Code de Anthropic) para escribir codigo, pruebas y documentacion. El equipo reviso, probo y es responsable de todo lo entregado; las decisiones de arquitectura estan justificadas en los ADR. Se partio de la plantilla oficial de Flutter.
