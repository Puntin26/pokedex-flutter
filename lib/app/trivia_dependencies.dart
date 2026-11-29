import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/trivia/data/local_trivia_repository.dart';
import '../features/trivia/domain/trivia_generator.dart';
import '../features/trivia/domain/trivia_repository.dart';
import 'pokemon_dependencies.dart';

final triviaRepositoryProvider = Provider<TriviaRepository>(
  (ref) => LocalTriviaRepository(ref.watch(appDatabaseProvider)),
);

final triviaGeneratorProvider = Provider((ref) => TriviaGenerator());
