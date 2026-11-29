import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/language_menu.dart';
import '../../../app/theme_menu.dart';
import '../../../l10n/l10n.dart';
import '../domain/pokemon.dart';
import 'catalog_filter_bar.dart';
import 'catalog_query_controller.dart';
import 'pokemon_catalog_controller.dart';
import 'pokemon_catalog_state.dart';
import 'pokemon_card.dart';
import 'pokemon_detail_page.dart';

class PokemonPage extends ConsumerWidget {
  const PokemonPage({super.key, this.cardTrailing});

  /// Accion por tarjeta que compone la app (el corazon de favoritos).
  final Widget Function(Pokemon pokemon)? cardTrailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(pokemonCatalogStateProvider);
    final l10n = context.l10n;
    final error = switch (catalog.error) {
      CatalogError.localRead => l10n.catalogReadError,
      CatalogError.sync when catalog.failure != null => failureMessage(
        l10n,
        catalog.failure,
      ),
      CatalogError.sync => l10n.catalogSyncError,
      null => null,
    };
    void retry() {
      ref.read(catalogSyncControllerProvider.notifier).retry();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: const [ThemeMenu(), LanguageMenu()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(error, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: catalog.isSyncing ? null : retry,
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            // Aparece cuando la consulta guardada ya se restauro (milisegundos).
            if (ref.watch(catalogQueryProvider).hasValue)
              const CatalogFilterBar(),
            if (catalog.isPartial)
              _PartialCatalogNotice(
                downloaded: catalog.partialDownloaded!,
                total: catalog.partialTotal!,
              ),
            if (catalog.isSyncing && catalog.pokemon.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(l10n.catalogUpdating),
              ),
            Expanded(
              child: _catalogBody(
                l10n,
                catalog,
                retry,
                () => ref.read(catalogQueryProvider.notifier).clearFilters(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _catalogBody(
    AppLocalizations l10n,
    PokemonCatalogState catalog,
    VoidCallback retry,
    VoidCallback clearFilters,
  ) {
    switch (catalog.status) {
      case PokemonCatalogStatus.noResults:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.catalogNoResults, textAlign: TextAlign.center),
                TextButton(
                  onPressed: clearFilters,
                  child: Text(l10n.clearFilters),
                ),
              ],
            ),
          ),
        );
      case PokemonCatalogStatus.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l10n.catalogLoading),
            ],
          ),
        );
      case PokemonCatalogStatus.empty:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.catalogEmpty),
              TextButton(onPressed: retry, child: Text(l10n.retry)),
            ],
          ),
        );
      case PokemonCatalogStatus.error:
        return Center(child: Text(l10n.catalogEmpty));
      case PokemonCatalogStatus.data:
        // Se construyen solo las tarjetas cercanas a la parte visible.
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: catalog.pokemon.length,
          itemBuilder: (context, index) {
            final pokemon = catalog.pokemon[index];
            final heroTag = 'catalog-${pokemon.id}';
            return PokemonCard(
              key: ValueKey(pokemon.id),
              pokemon: pokemon,
              heroTag: heroTag,
              trailing: cardTrailing?.call(pokemon),
              // El mismo corazon de la tarjeta aparece en el detalle (RF-DET-10).
              onTap: () => Navigator.of(context).push(
                pokemonDetailRoute(
                  pokemon.id,
                  heroTag: heroTag,
                  action: cardTrailing,
                ),
              ),
            );
          },
        );
    }
  }
}

// Con el catalogo incompleto, buscar y filtrar puede no encontrar todo (RF-FIL-05).
class _PartialCatalogNotice extends StatelessWidget {
  const _PartialCatalogNotice({required this.downloaded, required this.total});

  final int downloaded;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(context.l10n.catalogPartial(downloaded, total))),
        ],
      ),
    );
  }
}
