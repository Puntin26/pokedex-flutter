import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/connection_indicator.dart';
import '../../../app/home_shell.dart';
import '../../../l10n/l10n.dart';
import '../domain/pokemon.dart';
import 'catalog_filter_bar.dart';
import 'catalog_query_controller.dart';
import 'pokemon_catalog_controller.dart';
import 'pokemon_catalog_state.dart';
import 'pokeball_pattern.dart';
import 'pokemon_card.dart';
import 'pokemon_detail_page.dart';
import 'responsive.dart';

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

    final header = _CatalogHeader(
      notices: [
        if (error != null)
          _Notice(
            icon: Icons.error_outline,
            text: error,
            action: TextButton(
              onPressed: catalog.isSyncing ? null : retry,
              child: Text(l10n.retry),
            ),
          ),
        if (catalog.isPartial)
          _Notice(
            icon: Icons.info_outline,
            text: l10n.catalogPartial(
              catalog.partialDownloaded!,
              catalog.partialTotal!,
            ),
          ),
        if (catalog.isSyncing && catalog.pokemon.isNotEmpty)
          _Notice(icon: Icons.sync, text: l10n.catalogUpdating),
      ],
    );
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Silueta de Pokebola tenue detras del encabezado.
            Positioned(
              top: -90,
              right: -70,
              child: PokeballSilhouette(
                size: 300,
                color: scheme.onSurface.withValues(alpha: 0.05),
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: Row(
                    children: [
                      const HomeMenuButton(),
                      const Spacer(),
                      CatalogActions(queryProvider: catalogQueryProvider),
                    ],
                  ),
                ),
                // Fijo bajo la barra, como en las demas pantallas (IND-01).
                const ConnectionIndicatorBar(),
                Expanded(
                  child: _catalogBody(
                    l10n,
                    catalog,
                    header,
                    retry,
                    () =>
                        ref.read(catalogQueryProvider.notifier).clearFilters(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _catalogBody(
    AppLocalizations l10n,
    PokemonCatalogState catalog,
    Widget header,
    VoidCallback retry,
    VoidCallback clearFilters,
  ) {
    // Los estados sin tarjetas tambien llevan el encabezado: sin resultados
    // hay que poder corregir la busqueda.
    Widget withHeader(Widget state) => ListView(
      padding: const EdgeInsets.all(8),
      children: [
        header,
        Padding(padding: const EdgeInsets.all(24), child: state),
      ],
    );
    switch (catalog.status) {
      case PokemonCatalogStatus.noResults:
        return withHeader(
          Center(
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
          ),
        );
      case PokemonCatalogStatus.loading:
        return withHeader(
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(l10n.catalogLoading),
              ],
            ),
          ),
        );
      case PokemonCatalogStatus.empty:
        return withHeader(
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.catalogEmpty),
                TextButton(onPressed: retry, child: Text(l10n.retry)),
              ],
            ),
          ),
        );
      case PokemonCatalogStatus.error:
        return withHeader(Center(child: Text(l10n.catalogEmpty)));
      case PokemonCatalogStatus.data:
        // Se construyen solo las tarjetas cercanas a la parte visible.
        return ResponsiveCardList(
          header: header,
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

/// Titulo, subtitulo, buscador y avisos discretos; se desplaza con la lista.
class _CatalogHeader extends ConsumerWidget {
  const _CatalogHeader({required this.notices});

  final List<Widget> notices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.appTitle,
              style: text.displaySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.catalogSubtitle,
            style: text.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          // Aparece cuando la consulta guardada ya se restauro (milisegundos).
          if (ref.watch(catalogQueryProvider).hasValue)
            CatalogSearchField(queryProvider: catalogQueryProvider),
          for (final notice in notices) ...[const SizedBox(height: 8), notice],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Aviso compacto (error, catalogo parcial, actualizando): icono + texto.
/// Con el catalogo incompleto, buscar y filtrar puede no encontrar todo (RF-FIL-05).
class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
