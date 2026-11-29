# Diagramas

Diagramas de la solucion implementada (ENT-06, ENT-07, ENT-08). Estan en Mermaid: GitHub los muestra como imagen y se editan como texto junto al codigo.

## Arquitectura

Las flechas indican quien depende de quien. La UI nunca llega a la red: lee SQLite a traves de repositorios del dominio, y la red solo escribe en SQLite.

```mermaid
flowchart TB
  subgraph presentation["presentation (widgets + controladores Riverpod)"]
    UI["Catalogo · Detalle · Favoritos · Trivia · Pokemon Card"]
    IND["Indicador de conexion"]
  end

  subgraph app["app (composicion)"]
    PROV["Providers de dependencias<br/>tema · idioma · scheduler"]
  end

  subgraph domain["domain (Dart puro)"]
    REPO["Contratos: PokemonRepository,<br/>PokemonDetailRepository, FavoritesRepository,<br/>TriviaRepository, OfflineImageStore"]
    RULES["Reglas: TriviaGenerator, TriviaGame,<br/>logros, TypeMatchups, FreshnessPolicy"]
  end

  subgraph data["data"]
    LOCAL["Repositorios locales (Drift)"]
    COORD["Coordinadores de sync<br/>(catalogo y detalle)"]
    DTO["DTOs que validan respuestas"]
    REMOTE["Fuentes GraphQL"]
  end

  subgraph core["core"]
    DB[("SQLite<br/>pokedex.sqlite")]
    GQL["Cliente GraphQL<br/>(timeout, noCache)"]
    MON["ConnectionMonitor<br/>red + probe __typename"]
    RETRY["RetryPolicy · SyncScheduler"]
    IMG["LocalImageStore<br/>(archivos + LRU)"]
  end

  API[["PokeAPI GraphQL"]]
  FILES[("Carpeta de soporte<br/>images/")]

  UI --> REPO
  UI --> RULES
  IND --> MON
  PROV -.crea.-> LOCAL
  PROV -.crea.-> COORD
  PROV -.crea.-> IMG
  LOCAL -.implementa.-> REPO
  LOCAL -->|".watch()"| DB
  COORD --> REMOTE --> GQL --> API
  REMOTE --> DTO
  COORD -->|"transaccion"| LOCAL
  COORD --> RETRY
  RETRY --> MON
  MON --> GQL
  IMG --> DB
  IMG --> FILES
  IMG -->|"descarga"| API
```

## Modelo de datos local

Esquema version 3 (`lib/core/database/database_tables.dart`). Se muestran claves y columnas principales.

```mermaid
erDiagram
  generation ||--o{ species : "agrupa"
  species ||--o{ pokemon : "formas"
  species ||--o{ species_egg_group : ""
  egg_group ||--o{ species_egg_group : ""
  species ||--o{ evolution : "de / a"
  pokemon ||--o{ pokemon_type : ""
  type ||--o{ pokemon_type : ""
  pokemon ||--o{ pokemon_stat : ""
  stat ||--o{ pokemon_stat : ""
  pokemon ||--o{ pokemon_ability : ""
  ability ||--o{ pokemon_ability : ""
  pokemon ||--o{ pokemon_move : ""
  move ||--o{ pokemon_move : ""
  version_group ||--o{ pokemon_move : ""
  type ||--o{ move : "tipo"
  type ||--o{ type_efficacy : "atacante / defensor"
  pokemon ||--o| favorite : "usuario"
  trivia_result ||--|{ trivia_answer : "10 respuestas"
  pokemon ||--o{ trivia_answer : ""

  pokemon {
    int id PK "ID de PokeAPI"
    int national_number
    text name
    text image_url
    text shiny_image_url
    int species_id FK
    int height
    int weight
    int base_stat_total
    bool is_default
    datetime updated_at
  }
  type {
    int id PK
    text name
  }
  pokemon_type {
    int pokemon_id PK
    int type_id PK
    int slot
  }
  species {
    int id PK
    text name
    int generation_id FK
    int evolution_chain_id
  }
  generation {
    int id PK
    text name
    text region_name
  }
  evolution {
    int from_species_id PK
    int to_species_id PK
    text trigger
    int min_level
    text item_name
  }
  pokemon_move {
    int pokemon_id PK
    int move_id PK
    int version_group_id PK
    text learn_method PK
    int level_learned
  }
  type_efficacy {
    int attacker_type_id PK
    int defender_type_id PK
    int damage_factor "0, 50, 100, 200"
  }
  favorite {
    int pokemon_id PK
    datetime created_at
  }
  trivia_result {
    int id PK
    int score
    int correct_answers
    int total_questions
    datetime played_at
  }
  trivia_answer {
    int id PK
    int trivia_result_id FK
    int pokemon_id FK
    bool correct
    int answered_in_ms
  }
```

Tablas independientes (sin relaciones):

| Tabla | Clave | Uso |
|---|---|---|
| `sync_metadata` | `resource_key` (`pokemon_catalog`, `pokemon_detail:<id>`, `type_efficacy`) | Progreso (`next_offset`, `total_count`), estado, ultimo exito y error de cada recurso |
| `image_cache` | `url` | Archivo local, tamano, creacion y ultimo uso (indice para la limpieza LRU) |
| `achievement` | `key` | Logro desbloqueado y su fecha |
| `app_setting` | `key` | Preferencias: consulta del catalogo, idioma, tema |

Las tablas de usuario (`favorite`, `trivia_*`, `achievement`, `app_setting`) no se escriben nunca desde la sincronizacion.

## Flujo de sincronizacion del catalogo

```mermaid
sequenceDiagram
  autonumber
  participant S as SyncScheduler
  participant C as PokemonSyncCoordinator
  participant R as RetryPolicy
  participant G as GraphqlPokemonSource
  participant D as PokemonPageDto
  participant L as LocalPokemonRepository
  participant DB as SQLite
  participant UI as Pantalla

  Note over S: Al abrir la app, al volver Online<br/>o cada 15 min mientras Online
  S->>C: synchronize()
  alt ya hay una sync en curso
    C-->>S: devuelve la misma (lock)
  end
  C->>L: leer sync_metadata
  L-->>C: next_offset (reanuda o reinicia)
  loop hasta guardar el total
    C->>R: run(fetchPage)
    R->>G: fetchPage(limit 100, offset)
    alt timeout / red / 5xx / 429
      G-->>R: SyncFailure temporal
      R->>R: espera 2, 4, 8, 16, 32 s (+jitter)
      R->>G: reintento (max 5)
    end
    G-->>C: JSON
    C->>D: validar y mapear
    alt respuesta invalida
      D-->>C: SyncFailure(invalidResponse)
      C->>L: marcar fallo (datos intactos)
    else valida
      C->>L: savePage(pokemon, metadata)
      L->>DB: transaccion: upsert por ID + tipos + offset
      DB-->>UI: .watch() emite la lista nueva
    end
  end
  C->>L: metadata completa, last_success_at
  L-->>UI: indicador: "Datos remotos · actualizado HH:mm"
```

Si la transaccion falla, se revierte la pagina entera y el `offset` guardado no avanza: la siguiente sincronizacion reintenta desde la ultima pagina confirmada.

## Flujo al abrir el detalle

```mermaid
sequenceDiagram
  participant UI as Pantalla de detalle
  participant P as pokemonDetailProvider
  participant C as PokemonDetailSyncCoordinator
  participant DB as SQLite
  participant API as PokeAPI

  UI->>P: watchDetail(id)
  P->>DB: lectura local
  DB-->>UI: lo guardado (al menos los datos del catalogo)
  alt hay servicio
    UI->>C: synchronize(id) sin bloquear
    C->>API: consulta de detalle (+ tabla de tipos si falta)
    API-->>C: JSON
    C->>DB: transaccion: stats, habilidades, movimientos, evoluciones...
    DB-->>UI: .watch() completa la pantalla
  else sin servicio
    UI-->>UI: aviso "Sin el detalle completo" + Reintentar
  end
```
