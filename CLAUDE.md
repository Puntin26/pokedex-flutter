# Pokedex Flutter — guia para el asistente

Proyecto final ICC-451-T (PUCMM): Pokedex Flutter + GraphQL (PokeAPI) + Offline-First.
Equipo: Ian Alvarez y Willian Li Liang. Enunciado completo: `../INICIO.MD`.
Requiere Flutter 3.50.0 / Dart 3.14.

## Mapa minimo (para saber donde buscar, no para reemplazar el codigo)
- `lib/app/` composicion y providers de Riverpod (dependencias, conectividad).
- `lib/core/` base Drift (`database/`), cliente GraphQL (`network/`), conectividad, `SyncFailure`.
- `lib/features/<feature>/{domain,data,presentation}`.
- Flujo: `GraphqlPokemonSource` → `PokemonPageDto` → `PokemonSyncCoordinator` →
  `LocalPokemonRepository.savePage` (transaccion) → Drift `.watch()` → providers → widgets.
- Pruebas en `test/` (fakes en `test/support/`); prueba con red real en `tool/`.

## Como trabajar
1. Leer `contexto/REGLAS.md` y la tarea en curso de `contexto/PLAN.md`.
2. Buscar en el codigo con Grep/Glob y leer solo los archivos que importan. Nunca leer
   `*.g.dart`. Del enunciado `../INICIO.MD` leer solo el bloque del requisito (Grep por
   `RF-DET-05`, `PA-08`, `OF-19`...), nunca entero.
3. Para el historial y el "por que" de un cambio: `git log`, `git log -p <archivo>`, `git blame`.
4. Seguir el ciclo de `REGLAS.md` §H (prueba primero, causa raiz, verificar).

## Al terminar cada tarea (obligatorio)
1. `dart format --output=none --set-exit-if-changed lib test tool` · `flutter analyze` · `flutter test`
   — los tres en verde; si algo no se pudo correr, decirlo. El hook Stop
   (`.claude/hooks/verificar.sh`) los corre solo y bloquea el cierre si fallan.
2. Marcar `[x]` en `contexto/PLAN.md`.
3. Proponer el mensaje de commit (que + por que + requisito). No hacer commit/push sin permiso.

## Comandos
- Generar Drift: `dart run build_runner build --delete-conflicting-outputs`
- Simular API caida (PA-08, por ahora): `flutter run --dart-define=POKEAPI_ENDPOINT=https://127.0.0.1:1`
