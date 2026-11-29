# REGLAS QUE SIEMPRE SE SIGUEN + PRUEBAS NECESARIAS

> Si una regla choca con una peticion, avisar antes de romperla. Codigos (OF, IND, RF, RNF,
> PA, PS) son del enunciado `../../INICIO.MD`.

## A. Reglas de arquitectura (no negociables — se defienden en la presentacion)

1. **La UI solo lee SQLite.** Ningun widget ni provider de presentacion usa `GraphQLClient`,
   DTOs ni `AppDatabase` directamente. Todo pasa por un repositorio del dominio (OF-16, OF-17).
2. **GraphQL solo escribe en SQLite.** Respuesta remota → validar (DTO) → mapear a dominio →
   guardar en transaccion → la UI recibe el cambio por `.watch()` (OF-02, P-01).
3. **Capas por funcionalidad:** `lib/features/<feature>/{domain,data,presentation}`.
   - `domain/`: Dart puro. Prohibido importar `flutter`, `drift`, `graphql`, `riverpod`.
   - `data/`: Drift, GraphQL, DTOs, mappers, coordinadores. Traduce excepciones a `SyncFailure`.
   - `presentation/`: widgets, Notifiers, estados. Habla con contratos del dominio.
   - `core/`: solo lo transversal (db, red, conectividad, fallos). Nada especifico de un feature.
   - `app/`: composicion, providers de dependencias, router, tema.
4. **Dependencias inyectadas** con providers de Riverpod en `lib/app/` y sobreescribibles en
   tests (`ProviderScope(overrides: ...)`) (RNF-MAN-03).
5. **Nunca perder datos validos:** una respuesta fallida, parcial o invalida no borra ni
   sobrescribe nada (OF-04). Las escrituras de catalogo van en `database.transaction`.
6. **Upsert por clave estable** (id de PokeAPI). Nunca `insertOrReplace` sobre `pokemon`
   (borraria en cascada). Sin duplicados tras N sincronizaciones (PA-13).
7. **Datos del usuario intocables por la sync:** favoritos, trivia, logros y preferencias
   nunca se borran ni se sobrescriben desde el catalogo (OF-21, PS-11).
8. **En conflicto gana PokeAPI** para datos del catalogo (OF-19).
9. **Una sola sincronizacion por recurso a la vez** (lock compartido como `_activeSync`).
10. **Nada bloquea la UI:** la sync corre con `unawaited`/microtask; la pantalla se pinta con
    estado de carga o vacio de inmediato (OF-03). Parseo pesado → `Isolate.run` (RNF-REN-03).
11. **Estados explicitos** en cada pantalla: loading / data / empty / error con "Reintentar"
    (RF-CAT-04, PA-15).
12. **Indicador global** visible en todas las pantallas principales; texto + icono +
    `Semantics`; nunca dice Online si la API no responde (IND-01..07).
13. **Listas siempre lazy** (`ListView.builder`, `SliverList`, `GridView.builder`) (RNF-REN-01).

## B. Reglas de base de datos (Drift)

1. Cambiar tablas ⇒ subir `schemaVersion`, escribir migracion en `onUpgrade` que CONSERVE
   datos, generar dump `dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/`
   y test de migracion (vN-1 → vN con datos).
2. Despues de cambiar tablas: `dart run build_runner build --delete-conflicting-outputs`.
3. `*.g.dart` NUNCA se edita a mano.
4. Toda columna usada en `where`/`orderBy` frecuente lleva indice y se documenta (RNF-REN-02).
5. Restricciones (`check`, `unique`, FK) en la tabla, no solo en Dart.

## C. Reglas de codigo

1. `dart format` y `flutter analyze` sin errores NI advertencias antes de dar algo por listo
   (RNF-CAL-01/02).
2. Errores de infraestructura → `SyncFailure(kind, mensaje)`; la UI muestra `message`, nunca
   un stacktrace (RNF-CAL-03).
3. Comentarios solo en lo no evidente, en espanol, una linea (estilo actual del repo).
4. Toda request remota con timeout explicito (30 s catalogo, 5 s probe) (RNF-RES-01).
5. Textos visibles: mientras no exista i18n, en espanol; cuando exista (Fase 6), TODO texto
   nuevo va en los `.arb` (es + en), nunca hardcodeado.
6. Accesibilidad: botones/targets ≥ 48×48 dp, `Semantics`/`semanticLabel` en imagenes e
   iconos con significado, nada de estado solo por color, probar con `textScaler` 2.0
   (RNF-ACC-01..05).
7. Imagenes con `cacheWidth`/`cacheHeight` acorde al contenedor (RNF-REN-04).
8. No agregar dependencias sin justificarlas en README (RNF-MAN-04) y en el commit.
9. No incorporar codigo que el equipo no pueda explicar (§15.1 eliminatorio). Preferir lo
   simple; cada archivo nuevo debe poder explicarse en 1 minuto.

## D. Reglas de proceso

1. **Antes de codear:** leer lo indicado en `CLAUDE.md` (seccion "Que leer").
2. **Un cambio = una tarea del PLAN.** No mezclar fases.
3. **Al terminar un cambio:**
   - correr las verificaciones de §F;
   - marcar la tarea en `contexto/PLAN.md` (`[x]`);
   - el mensaje de commit lleva el historial: titulo (que) + cuerpo (por que + requisito,
     ej. `Por que: OF-12/PA-07, la reconexion no disparaba la sync`);
   - si es decision de impacto → ADR en `Documentacion/` (minimo 2 ADR, ENT-10).
4. **Git:** commits pequenos y descriptivos en espanol; ambos integrantes deben tener commits
   (ENT-02/03). Solo hacer commit/push cuando el usuario lo pida. Declarar uso de IA en README.
5. No se usan videos como evidencia: todo PA debe poder demostrarse en vivo (§13).

## E. Pruebas necesarias por tipo de cambio

| Si cambias... | Debes agregar/actualizar |
|---|---|
| DTO o query GraphQL | test de parseo valido + cada caso invalido (`pokemon_page_dto_test` como modelo) y respuesta de ejemplo en `test/support/` |
| Fuente remota | test de traduccion de errores: timeout, red, 429, HTTP 5xx, errores GraphQL/parciales |
| Repositorio / tablas | test con `AppDatabase(NativeDatabase.memory())`: upsert sin duplicados, transaccion con rollback, FK, stream emite cambios, datos de usuario intactos |
| Migracion | test vN-1 → vN conservando filas (usar `drift_schemas/`) |
| Coordinador de sync | reanudacion, reinicio, lock (llamadas simultaneas = 1 descarga), fallo no borra datos, 3 syncs sin duplicados, backoff/limite de intentos (con reloj falso) |
| Conectividad / indicador | cada estado (online/offline/servicio no disponible/sincronizando), Semantics, no parpadeo, resultado viejo no pisa el nuevo |
| Pantalla nueva | widget test de loading / data / empty / error + Reintentar, texto 200 %, pantalla estrecha, sin red |
| Favoritos / trivia / preferencias | persisten tras recrear la DB (reinicio), no los toca una sync |

Patrones de test del repo: `ProviderScope(overrides: [...])`, fuentes remotas falsas,
`NativeDatabase.memory()`, `tester.pump` controlado. Nada de red real en `test/`
(la prueba real vive en `tool/pokeapi_smoke_test.dart`).

## F. Verificacion obligatoria antes de cerrar una tarea

```powershell
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test
```
Antes de cada entrega/commit grande, ademas:
```powershell
flutter build apk --debug
flutter test tool/pokeapi_smoke_test.dart   # requiere Internet
```
Requisito: Flutter 3.50.0 / Dart 3.14 (`flutter --version`).

## G. Pruebas de aceptacion manuales (ensayar todas antes de la presentacion)

| PA | Que demostrar | Como |
|---|---|---|
| 01 | 1a ejecucion online, navegar sin esperar | instalacion limpia |
| 02 | Detalle no guardado se baja, persiste y se ve | log GraphQL en consola |
| 03 | Catalogo y detalle offline con indicador Offline + fecha | modo avion |
| 04 | Cierre forzado y reapertura offline | modo avion + matar app |
| 05 | Buscar/filtrar/ordenar offline, aviso de catalogo parcial | modo avion |
| 06 | Favoritos offline + reinicio | modo avion |
| 07 | Reconexion automatica → Sincronizando → Online | quitar modo avion sin tocar |
| 08 | API caida con red → Servicio no disponible + backoff en consola | interruptor debug |
| 09 | Interrumpir sync, sin datos parciales, metadatos correctos | modo avion a mitad / matar app |
| 10 | Imagenes guardadas offline tras reinicio; respaldo para las demas | modo avion + reinicio |
| 11 | Partida de trivia completa offline | modo avion |
| 12 | 4 estados del indicador en 2 pantallas | combinar lo anterior |
| 13 | 3 syncs seguidas sin cambiar conteos | App Inspection de Android Studio |
| 14 | Scroll y navegacion fluidos durante sync | en vivo |
| 15 | Instalacion limpia offline: estados vacios utiles | modo avion desde cero |
| 16 | Editar nombre/tipo en la DB → se restaura | App Inspection → abrir detalle |

## H. Ciclo de trabajo y regla anti-parche

**Ciclo para cada tarea o bug:**
1. **Entender:** leer el requisito (Grep en `INICIO.MD`) y el codigo afectado.
2. **Reproducir:** escribir primero un test que FALLE mostrando el bug o el comportamiento
   que falta. Si no se puede escribir el test, todavia no se entiende el problema.
3. **Causa raiz:** responder por escrito "falla porque X, en `archivo:linea`". Preguntar
   "por que" hasta llegar a la decision de diseno que lo permite, no al sintoma.
4. **Arreglar en la capa correcta** (dato invalido → DTO; persistencia → repositorio/tabla;
   estado → controller; nunca tapar en el widget lo que falla en `data/`).
5. **Verificar:** el test nuevo pasa, TODA la suite pasa, `analyze` limpio. Buscar con Grep
   el mismo patron en otros archivos y corregirlo tambien.
6. **Explicar:** en el resumen y en el commit: causa, arreglo y por que no se repetira.

**Prohibido (son parches, no arreglos):**
- `try/catch` que traga el error, o `catch (_) {}` sin manejo ni razon escrita.
- Agregar `?`, `!`, `?? valor` o `if (x == null) return` solo para que deje de explotar,
  sin saber por que llega null.
- `Future.delayed`, `pump(Duration)` largos o reintentos para "esperar a que funcione".
- Cambiar, debilitar, saltar (`skip`) o borrar un test para que pase.
- `// ignore:` de lints o subir timeouts sin justificar.
- Casos especiales por id/nombre de Pokemon concreto.
- Borrar datos locales o la base para "arreglar" un estado raro.
- Decir "listo" sin haber corrido las pruebas.

Si el arreglo correcto es grande o toca otra fase, decirlo y proponer opciones en vez de
parchear.


REGLA IMPORTANTE. NO SALIR COMO COLABORADOR EN GITHUB
