import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/domain/sync_metadata.dart';
import 'package:pokedex/features/pokemon/data/local_pokemon_repository.dart';
import 'package:pokedex/features/pokemon/domain/pokemon.dart';
import 'package:pokedex/features/trivia/data/local_trivia_repository.dart';

Pokemon pokemon(int id, {bool isDefault = true, bool hasImage = true}) =>
    Pokemon(
      id: id,
      nationalNumber: id,
      name: 'pokemon-$id',
      imageUrl: hasImage ? 'https://example.com/$id.png' : null,
      isDefault: isDefault,
      updatedAt: DateTime.utc(2026),
      types: const [
        PokemonTypeSlot(type: PokemonType(id: 12, name: 'grass'), slot: 1),
      ],
    );

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<void> cacheImage(int id) => database
      .into(database.imageCacheEntries)
      .insert(
        ImageCacheEntriesCompanion.insert(
          url: 'https://example.com/$id.png',
          localPath: 'imagen-$id',
          sizeBytes: 10,
          createdAt: DateTime.utc(2026),
          lastAccessedAt: DateTime.utc(2026),
        ),
      );

  test('Solo ofrece Pokemon por defecto con imagen guardada (OF-09)', () async {
    await LocalPokemonRepository(database).savePage(
      [
        pokemon(1),
        pokemon(2),
        pokemon(3, hasImage: false),
        pokemon(10001, isDefault: false),
        pokemon(4),
      ],
      SyncMetadata(
        resourceKey: 'pokemon_catalog',
        nextOffset: 5,
        totalCount: 5,
        status: SyncStatus.success,
        lastSuccessAt: DateTime.utc(2026),
        isComplete: true,
      ),
    );
    await cacheImage(1);
    await cacheImage(4);
    await cacheImage(10001);

    final candidates = await LocalTriviaRepository(database).loadCandidates();

    expect(candidates.map((c) => c.pokemonId), [1, 4]);
    expect(candidates.first.name, 'pokemon-1');
    expect(candidates.first.imageUrl, 'https://example.com/1.png');
  });

  test('Sin catalogo ni imagenes no hay candidatos', () async {
    expect(await LocalTriviaRepository(database).loadCandidates(), isEmpty);
  });
}
