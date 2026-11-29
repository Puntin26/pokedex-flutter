import '../../../core/domain/sync_failure.dart';
import '../domain/pokemon.dart';

// noResults: hay catalogo local, pero la busqueda o los filtros no coinciden.
enum PokemonCatalogStatus { loading, data, empty, noResults, error }

// Que fallo; la pantalla elige el texto en el idioma activo.
enum CatalogError { localRead, sync }

class PokemonCatalogState {
  const PokemonCatalogState({
    required this.status,
    required this.pokemon,
    required this.isSyncing,
    this.error,
    this.failure,
    this.partialDownloaded,
    this.partialTotal,
  });

  final PokemonCatalogStatus status;
  final List<Pokemon> pokemon;
  final bool isSyncing;
  final CatalogError? error;
  // Causa de un fallo de sync, si se conoce (red, timeout...).
  final SyncFailure? failure;
  // Con valor solo si el catalogo local esta incompleto (RF-FIL-05).
  final int? partialDownloaded;
  final int? partialTotal;

  bool get isPartial => partialTotal != null;
}
