# ADR-004: Estado e inyeccion de dependencias con Riverpod

Estado: aceptada. Fecha: 29 de noviembre de 2026.

## Contexto

La app combina varias fuentes de cambio: consultas de SQLite que emiten al guardar (ADR-001), una sincronizacion que corre en segundo plano (ADR-002), el estado de la conexion, preferencias del usuario (idioma, tema, filtros) y una partida de trivia con temporizador. Las pantallas deben reaccionar a todo eso sin conocer de donde viene (RNF-MAN-03), y las pruebas tienen que poder reemplazar la base, la red, el reloj y el azar por versiones falsas sin cambiar el codigo de produccion.

## Decision

Se usa **flutter_riverpod 3** para dos cosas:

- **Inyeccion de dependencias.** Cada dependencia (base de datos, cliente GraphQL, repositorios, coordinadores, almacen de imagenes, reloj, generador de trivia) se crea en un `Provider` dentro de `lib/app/`. Las pruebas los reemplazan con `overrides`: SQLite en memoria, fuentes remotas falsas, `Random` con semilla, reloj fijo. Asi hay mas de 300 pruebas sin red ni plugins.
- **Estado observable.** Los datos de SQLite llegan como `StreamProvider` (el `Stream` de `.watch()`), las preferencias como `AsyncNotifier` que leen y escriben `app_setting`, y la logica de pantalla como `Notifier` con estados explicitos (por ejemplo la trivia: inicio → cargando → datos insuficientes / jugando → terminada). Los widgets solo hacen `ref.watch` y llaman metodos del controlador.

Convenciones:

- Los providers de `presentation` dependen de contratos del dominio, nunca de Drift ni de GraphQL.
- Los providers que leen datos desactivan el reintento automatico de Riverpod 3 (`retry: null`): un error se muestra con su boton "Reintentar" en vez de repetirse en silencio.
- Las dependencias con recursos (base, cliente, coordinador) se liberan en `ref.onDispose`.
- Lo que debe sobrevivir al cambio de pestana (catalogo, partida de trivia) no es `autoDispose`; lo que depende de una pantalla abierta (detalle de un Pokemon, ruta de una imagen) si lo es.

## Alternativas

- **`setState` + `InheritedWidget` a mano**: suficiente para pantallas aisladas, pero obliga a pasar dependencias por constructores y a escribir la invalidacion de cada fuente; las pruebas tendrian que construir el arbol completo.
- **BLoC (`flutter_bloc`)**: separa bien eventos y estados, pero agrega una clase de evento por accion y otra dependencia para la inyeccion (`get_it` o `RepositoryProvider`). Para este tamano de app es mas codigo que explicar.
- **Provider**: predecesor de Riverpod; depende del `BuildContext` para leer dependencias y no detecta en compilacion un provider faltante.
- **`get_it` como localizador de servicios**: resuelve la inyeccion pero no el estado reactivo, y un global mutable complica aislar las pruebas.

## Consecuencias

Cada pantalla se prueba montando la app real con algunas dependencias reemplazadas, y los cambios de SQLite llegan a la UI sin codigo de sincronizacion manual. El costo es aprender los tipos de provider y sus reglas (`watch` en `build`, `read` en acciones, `ref.mounted` tras un `await`). Un provider olvidado sin `retry: null` puede reintentar en silencio; por eso la convencion queda escrita aqui.

Implementacion: [dependencias del catalogo](<../lib/app/pokemon_dependencies.dart>), [imagenes](<../lib/app/image_dependencies.dart>), [trivia](<../lib/app/trivia_dependencies.dart>), [controlador del catalogo](<../lib/features/pokemon/presentation/pokemon_catalog_controller.dart>) y [controlador de la trivia](<../lib/features/trivia/presentation/trivia_controller.dart>). El arnes de pruebas con los `overrides` esta en `test/support/app_harness.dart`.
