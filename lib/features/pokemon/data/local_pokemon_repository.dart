import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/sync_metadata_store.dart';
import '../../../core/domain/sync_metadata.dart';
import '../domain/catalog_query.dart';
import '../domain/pokemon.dart';
import '../domain/pokemon_repository.dart';
import 'catalog_query_sql.dart';
import 'pokemon_row_mapper.dart';
import 'pokemon_writer.dart';

class LocalPokemonRepository implements PokemonRepository {
  LocalPokemonRepository(this.database)
    : _writer = PokemonWriter(database),
      _metadata = SyncMetadataStore(database);

  final AppDatabase database;
  final PokemonWriter _writer;
  final SyncMetadataStore _metadata;

  @override
  Stream<List<Pokemon>> watchCatalog([
    CatalogQuery query = const CatalogQuery(),
  ]) {
    final pokemon = database.pokemonRecords;
    final links = database.pokemonTypeLinks;
    final types = database.pokemonTypes;
    final species = database.pokemonSpecies;
    final generations = database.generations;
    final select = database.select(pokemon).join([
      leftOuterJoin(links, links.pokemonId.equalsExp(pokemon.id)),
      leftOuterJoin(types, types.id.equalsExp(links.typeId)),
      leftOuterJoin(species, species.id.equalsExp(pokemon.speciesId)),
      leftOuterJoin(
        generations,
        generations.id.equalsExp(species.generationId),
      ),
    ]);

    // Todo el filtrado y el orden ocurre en SQLite, no en Dart (RNF-REN-02).
    whereCatalogQuery(database, select, query);
    select.orderBy(catalogOrdering(database, query));
    return select.watch().map((rows) => mapPokemonRows(rows, database));
  }

  // Solo las habilidades que tiene algun Pokemon guardado, por nombre.
  @override
  Stream<List<Ability>> watchAbilities() {
    final abilities = database.abilities;
    final links = database.pokemonAbilities;
    final query = database.selectOnly(abilities, distinct: true)
      ..addColumns([abilities.id, abilities.name])
      ..join([innerJoin(links, links.abilityId.equalsExp(abilities.id))])
      ..orderBy([OrderingTerm.asc(abilities.name)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => Ability(
              id: row.read(abilities.id)!,
              name: row.read(abilities.name)!,
            ),
          )
          .toList(),
    );
  }

  @override
  Stream<List<Generation>> watchGenerations() {
    final query = database.select(database.generations)
      ..orderBy([(table) => OrderingTerm.asc(table.id)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => Generation(
              id: row.id,
              name: row.name,
              regionName: row.regionName,
            ),
          )
          .toList(),
    );
  }

  // Solo tipos que tiene algun Pokemon: los de movimientos (shadow) no filtran.
  @override
  Stream<List<PokemonType>> watchTypes() {
    final types = database.pokemonTypes;
    final links = database.pokemonTypeLinks;
    final query = database.selectOnly(types, distinct: true)
      ..addColumns([types.id, types.name])
      ..join([innerJoin(links, links.typeId.equalsExp(types.id))])
      ..orderBy([OrderingTerm.asc(types.name)]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => PokemonType(
              id: row.read(types.id)!,
              name: row.read(types.name)!,
            ),
          )
          .toList(),
    );
  }

  @override
  Stream<SyncMetadata?> watchSyncMetadata(String resourceKey) =>
      _metadata.watch(resourceKey);

  @override
  Future<SyncMetadata?> readSyncMetadata(String resourceKey) =>
      _metadata.read(resourceKey);

  @override
  Future<void> savePage(List<Pokemon> pokemon, SyncMetadata metadata) {
    return database.transaction(() async {
      for (final item in pokemon) {
        await _writer.upsertPokemon(item);
      }
      // El offset solo cambia si se confirma la pagina completa.
      await _metadata.save(metadata);
    });
  }

  @override
  Future<void> updateSyncStatus(
    String resourceKey,
    SyncStatus status, {
    String? lastError,
  }) => _metadata.updateStatus(resourceKey, status, lastError: lastError);
}
