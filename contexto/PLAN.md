# PLAN DE TRABAJO — Proyecto final Pokedex Offline-First

> Basado en `../../INICIO.MD` y en el codigo al 2026-11-16. Orden pensado por peso en la
> rubrica y requisitos indispensables (§17.3): primero lo que puede reprobar, luego lo que da
> mas puntos. Marcar `[x]` al terminar; el detalle del cambio va en el commit.
> Leyenda: **[IND]** = indispensable §17.3 · (Obl/Rec/Opc) = nivel del enunciado.

## Rubrica (para priorizar)
Offline-First y sync 30 · Arquitectura y estado 25 · GraphQL 15 · UI/UX 10 · Funcionalidades 10
· Docs y defensa 5 · Gamificacion 5. Minimo 80 % de obligatorios + todos los [IND].

---

## Fase 0 — Preparacion
- [x] Documentos de contexto (`CLAUDE.md`, `contexto/REGLAS.md`, `contexto/PLAN.md`).
- [x] Actualizar Flutter local a 3.50.0 (`flutter upgrade`) y confirmar 69 tests verdes.
- [~] ~~Crear issues en GitHub por fase~~ — descartado por el equipo (2026-11-26).

## Fase 1 — Sincronizacion resiliente + indicador completo  **[IND]** (rubrica 30 + 10)
Objetivo: PA-07, PA-08, PA-09, PA-12, PA-16 (catalogo) demostrables.
- [x] 1.1 Politica de reintentos en `core/sync/retry_policy.dart`: backoff exponencial
      (ej. 2 s, 4 s, 8 s, 16 s, 32 s, max 5 intentos, con jitter), reintenta solo
      timeout/network/serviceUnavailable/rateLimited; log en consola de cada intento (PA-08).
      Reloj inyectable para testear. (RNF-RES-02, OF-15)
- [x] 1.2 Estado de sync observable: `SyncActivity {idle, syncing, waitingRetry, failed}`
      separado de `ConnectionStatus` (§7.4, dos dimensiones independientes).
- [x] 1.3 `SyncScheduler` (en `app/` o `core/sync/`): escucha `connectionStatusProvider`;
      al pasar a online → sincroniza; timer periodico (ej. 15 min) mientras online; al iniciar.
      Usa el lock del coordinador. (OF-11, OF-12, OF-14, OF-20)
- [x] 1.4 Politica de vigencia (PS-03): catalogo "desactualizado" si `lastSuccessAt` > 24 h;
      la sync periodica re-descarga y sobrescribe por upsert → restaura alteraciones (OF-19,
      PS-12: estrategia = sobrescritura completa en cada actualizacion; documentar).
- [x] 1.5 Indicador v2: linea 1 = conexion (Online/Offline/Servicio no disponible) +
      icono de Sincronizando superpuesto; linea 2 = "Datos locales · actualizado HH:mm" o
      "Datos remotos · actualizado HH:mm" desde `sync_metadata.lastSuccessAt`;
      debounce de 1–2 s para no parpadear (IND-03, IND-04, IND-06, IND-07).
- [x] 1.6 Interruptor de depuracion para PA-08 sin reinstalar: endpoint "roto" activable en
      runtime (pantalla de ajustes debug o pulsacion larga en el indicador, solo `kDebugMode`).
- [x] 1.7 Tests: backoff con reloj falso, reconexion dispara una sola sync, periodica,
      indicador en 4 estados + Semantics, sin parpadeo.
- [x] 1.8 ADR-002: "Politica de sincronizacion y reintentos".

## Fase 2 — Esquema v2 + busqueda, filtros y orden (rubrica 15 + 10)
- [x] 2.1 Disenar esquema v2 COMPLETO de una vez (evita migrar 3 veces): `pokemon` +
      `generation_id`, `species_id`, `height`, `weight`, `base_stat_total`, `is_default`;
      nuevas tablas `stat`, `pokemon_stat`, `ability`, `pokemon_ability`, `move`,
      `pokemon_move`, `evolution`, `egg_group`/`pokemon_egg_group`, `trivia_result`,
      `trivia_answer`, `achievement`, `app_setting` (clave/valor), `image_cache` (PS-08).
      Basarse en Diagrama 6. Documentar en README (PS-01, ENT-07).
- [x] 2.2 Migracion v1→v2 que conserva catalogo y favoritos + dump `drift_schema_v2.json` + test.
- [x] 2.3 Ampliar la query del catalogo: `pokemon_species { generation_id }` y stats para
      `base_stat_total` (solo campos necesarios). Actualizar DTO + tests.
- [x] 2.4 Indices: `name`, `generation_id`, `base_stat_total`, `pokemon_type(type_id)` (RNF-REN-02).
- [x] 2.5 Repositorio: `watchCatalog(CatalogQuery)` con nombre (LIKE), tipo, generacion,
      orden (numero, nombre, total) — todo en SQL, no en Dart.
- [x] 2.6 UI: buscador con debounce 400 ms (RF-CAT-03), chips/menus de tipo y generacion
      (RF-FIL-01), selector de orden (RF-FIL-03), aviso "Catalogo parcial: X de Y" si
      `!isComplete` (RF-FIL-05).
- [x] 2.7 Persistir busqueda/filtros/orden en `app_setting` (RF-FIL-04).
- [x] 2.8 Tests de consultas, debounce y persistencia de filtros.
- [x] (Rec) 2.9 Filtro por habilidad (RF-FIL-02). Region descartada: equivale al filtro de generacion.

## Fase 3 — Navegacion + Favoritos (rubrica 10 + 10)
- [x] 3.1 Shell con `NavigationBar` (Catalogo, Favoritos, Trivia) usando rutas simples de
      Navigator (sin dependencia nueva salvo justificarla); indicador sigue global.
- [x] 3.2 Providers de favoritos en `app/` + `isFavorite(id)` reactivo.
- [x] 3.3 Boton favorito animado (escala/corazon) en card y detalle (RF-COM-03, RF-DET-10),
      persistencia < 150 ms (RF-FAV-04).
- [x] 3.4 `FavoritesPage` con estados loading/data/empty (PA-15) (RF-FAV-02).
- [x] 3.5 Tests: alta/baja offline, reactividad en catalogo y favoritos, sobrevive reinicio.

## Fase 4 — Detalle de Pokemon (rubrica 10; mayor bloque de RF obligatorios)
- [x] 4.1 Query de detalle por id (stats, habilidades con efecto corto, movimientos por
      version group y metodo, cadena evolutiva con trigger, egg groups, formas, sprites shiny).
- [x] 4.2 `PokemonDetailSyncCoordinator`: recurso `pokemon_detail:<id>` en `sync_metadata`;
      al abrir el detalle: mostrar local inmediato → si online, descargar, validar, guardar en
      transaccion (OF-20 "al abrir detalle", PA-02, PA-16).
- [x] 4.3 Pantalla de detalle con Hero desde la card (RF-COM-02) y secciones:
      identidad + artwork/sprite (DET-01), stats barras con valor/%/total (DET-02),
      habilidades + "Oculta" + efecto 140–160 chars (DET-03), evoluciones con ramas o
      "No evoluciona" (DET-04), movimientos filtrables/ordenables lazy (DET-05),
      metadatos (DET-07), selector de formas (DET-08), toggle shiny (DET-09),
      favorito + compartir (DET-10).
- [x] 4.4 Matchups de tipo (DET-06): tabla de efectividad de tipos local (constante en dominio
      o tabla `type_efficacy` sincronizada) → x4, x2, x0.5, x0.25, x0.
- [x] 4.5 Tests del DTO de detalle, del coordinador y widget tests por estado.

## Fase 5 — Imagenes offline (OF-08, PA-10, PS-08)
- [x] 5.1 Guardar artwork en disco (directorio de soporte de la app) al sincronizar o al
      mostrarse; tabla `image_cache` con ruta, tamano y fecha; limite (ej. 150 MB) y limpieza
      LRU. Alternativa: `cached_network_image` — decidir y justificar en ADR.
- [x] 5.2 Card y detalle leen primero la ruta local; respaldo si no existe.
- [x] 5.3 Tests con archivos temporales.

## Fase 6 — Trivia + i18n (rubrica 5 + OF-09) — obligatorio
- [x] 6.1 i18n: `flutter_localizations` + `intl` + ARB `es`/`en`; migrar todos los textos
      (RF-TRV-06 obligatorio, RF-COM-05 recomendado). Aqui se corrigen las tildes.
- [x] 6.2 Dominio trivia: generador de preguntas desde SQLite (4 opciones), umbral minimo
      (ej. 20 Pokemon con imagen local) (RF-TRV-05).
- [x] 6.3 UI: silueta (`ColorFiltered` negro), revelado, puntuacion, temporizador 15 s
      (RF-TRV-01/02).
- [x] 6.4 Guardar `trivia_result` + `trivia_answer`; ranking local top 10 (RF-TRV-03).
- [x] 6.5 Logros con umbrales documentados (ej. primera partida, 10 aciertos seguidos,
      100 puntos, 50 partidas) (RF-TRV-04).
- [x] 6.6 Tests: generador, puntaje, persistencia, umbral insuficiente → mensaje.

## Fase 7 — Complementarias, UI y accesibilidad
- [x] 7.1 "Pokemon Card" como imagen (`RepaintBoundary` → PNG) + compartir (`share_plus`) (RF-COM-01).
- [x] 7.2 Tema claro/oscuro + color por tipo de Pokemon (RF-COM-06, RF-CAT-07).
- [x] 7.3 Layout responsivo: grid en pantallas anchas (RF-CAT-06).
- [x] 7.4 Auditoria a11y: 48 dp, contraste 4.5:1, texto 200 %, Semantics (RNF-ACC).
- [x] 7.4b Detalle inmersivo con pestañas (Detalles/Movimientos/Estadísticas/Evoluciones) sobre
      el color del tipo; esquema v4 con categoria y descripcion de la especie (RF-DET-01..10).
- [x] 7.4c Catalogo rediseñado: menu lateral (Pokémon/Favoritos/Trivia), tarjetas del color
      del tipo con imagen que sobresale, filtros en hojas inferiores e indicador compacto
      (siempre visible por IND-01/04) (RF-CAT-03/06/07, RF-FIL-01..03).
- [x] 7.4d Menu lateral con encabezado Pokedex y barra superior con el color de cada
      seccion (Favoritos, Trivia) (RF-COM-06, RNF-ACC).
- [x] 7.4e Trivia rediseñada: escenario con rayos, reloj circular, opciones A-D, racha y
      resultado con trofeo y estrellas (RF-TRV-01..04, RNF-ACC).
- [x] 7.4f Favoritos con el mismo buscador, filtros y orden que el catalogo (consulta propia
      y guardada, filtrado en SQLite; orden "agregados recientemente") (RF-FAV-02, RF-FIL-01..04).
- [x] 7.4g Indicador de conexion como chip arriba a la izquierda en catalogo, favoritos,
      trivia y detalle; al tocarlo, hoja con procedencia y vigencia (IND-01..07).
- [ ] (Rec) 7.5 Mapa ilustrado de regiones (RF-COM-07) — solo si sobra tiempo.
- [ ] (Opc) 7.6 Onboarding animado (RF-COM-08).

## Fase 8 — Entrega y defensa
- [x] 8.1 README ENT-05 completo (13 puntos) + declaracion de IA (Codex y Claude).
- [x] 8.2 Diagramas propios: arquitectura, modelo de datos, flujo de sync (ENT-06..08).
- [x] 8.3 ADRs: 002 sync/reintentos, 003 imagenes, 004 estado/Riverpod (minimo 2 total).
- [ ] 8.4 Capturas: pantallas principales + indicador en 4 estados (ENT-11).
- [ ] 8.5 Medicion con DevTools en profile (RNF-REN-05, recomendado).
- [ ] 8.6 Ensayo de PA-01..PA-16 en el dispositivo de demo (tabla en `REGLAS.md` §G) con datos
      precargados, interruptor PA-08 e inspector de DB listos.
- [ ] 8.7 Ensayo de defensa: cada integrante explica el recorrido PokeAPI → UI, OF-19 y
      cualquier archivo.

---

## Decisiones abiertas (resolver antes de su fase)
1. ~~Router~~ → **Navigator simple + IndexedStack, sin dependencia nueva** (decidido 2026-11-26).
2. ~~Imagenes~~ → **implementacion propia + tabla `image_cache`** (decidido 2026-11-26).
3. ~~Matchups~~ → **tabla `type_efficacy` sincronizada desde PokeAPI** (decidido 2026-11-26).
4. ~~Version group por defecto~~ → **el mas reciente en que el Pokemon tiene movimientos** (decidido 2026-11-26).
