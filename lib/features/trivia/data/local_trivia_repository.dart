import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/trivia_question.dart';
import '../domain/trivia_repository.dart';

class LocalTriviaRepository implements TriviaRepository {
  LocalTriviaRepository(this.database);

  final AppDatabase database;

  @override
  Future<List<TriviaCandidate>> loadCandidates() async {
    final pokemon = database.pokemonRecords;
    final images = database.imageCacheEntries;
    // Solo formas por defecto: "pikachu-cosplay" no es una respuesta justa.
    final query =
        database.select(pokemon).join([
            innerJoin(images, images.url.equalsExp(pokemon.imageUrl)),
          ])
          ..where(pokemon.isDefault.equals(true))
          ..orderBy([OrderingTerm.asc(pokemon.nationalNumber)]);
    final rows = await query.get();
    return [
      for (final row in rows)
        TriviaCandidate(
          pokemonId: row.readTable(pokemon).id,
          name: row.readTable(pokemon).name,
          imageUrl: row.readTable(images).url,
        ),
    ];
  }
}
