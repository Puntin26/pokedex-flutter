import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/connection_indicator.dart';
import '../../../app/share_provider.dart';
import '../../../core/domain/sync_failure.dart';
import '../../../l10n/l10n.dart';
import '../domain/pokemon.dart';
import '../domain/pokemon_detail.dart';
import '../../../app/theme.dart';
import 'detail_labels.dart';
import 'detail_sections.dart';
import 'pokemon_card_page.dart';
import 'responsive.dart';
import 'pokemon_detail_providers.dart';

/// Acciones que compone quien abre el detalle (el corazon de favoritos): asi
/// la feature pokemon no depende de favorites.
typedef PokemonAction = Widget Function(Pokemon pokemon);

Route<void> pokemonDetailRoute(
  int pokemonId, {
  Object? heroTag,
  PokemonAction? action,
}) => MaterialPageRoute<void>(
  builder: (_) => PokemonDetailPage(
    pokemonId: pokemonId,
    heroTag: heroTag ?? 'detail-$pokemonId',
    action: action,
  ),
);

/// Detalle de un Pokemon. Muestra al instante lo que hay en SQLite y, si hay
/// servicio, descarga el detalle completo sin bloquear (OF-20, PA-02).
class PokemonDetailPage extends ConsumerStatefulWidget {
  const PokemonDetailPage({
    super.key,
    required this.pokemonId,
    required this.heroTag,
    this.action,
  });

  final int pokemonId;
  final Object heroTag;
  final PokemonAction? action;

  @override
  ConsumerState<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends ConsumerState<PokemonDetailPage>
    with SingleTickerProviderStateMixin {
  bool _showShiny = false;
  // Detalles, Movimientos, Estadisticas, Evoluciones.
  late final TabController _tabs = TabController(length: 4, vsync: this)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _retry() => ref
      .read(detailSyncControllerProvider(widget.pokemonId).notifier)
      .synchronize();

  void _open(int pokemonId, {bool replace = false}) {
    final route = pokemonDetailRoute(pokemonId, action: widget.action);
    final navigator = Navigator.of(context);
    // Cambiar de forma reemplaza la pantalla; abrir una evolucion apila.
    replace ? navigator.pushReplacement(route) : navigator.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(pokemonDetailProvider(widget.pokemonId));
    final sync = ref.watch(detailSyncControllerProvider(widget.pokemonId));
    final pokemon = detail.value?.pokemon;
    // Toda la pantalla toma el color del tipo principal (RF-CAT-07).
    final types = pokemon?.types ?? const <PokemonTypeSlot>[];
    final background = immersiveTypeColor(
      types.isEmpty ? null : types.first.type.name,
    );
    return Theme(
      data: immersiveTheme(background),
      child: Scaffold(
        appBar: pokemon == null
            ? AppBar(
                backgroundColor: background,
                title: Text(context.l10n.pokemonFallbackTitle),
                bottom: const ConnectionIndicatorBar(onColor: true),
              )
            : null,
        body: switch (detail) {
          AsyncData(value: final PokemonDetail value) => _content(
            value,
            sync,
            background,
          ),
          AsyncData() => SafeArea(child: _notStored(sync)),
          AsyncError() => SafeArea(
            child: _message(
              context.l10n.detailReadError,
              onRetry: () =>
                  ref.invalidate(pokemonDetailProvider(widget.pokemonId)),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }

  Widget _content(
    PokemonDetail detail,
    AsyncValue<void> sync,
    Color background,
  ) {
    final l10n = context.l10n;
    return ReadableWidth(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: background,
            surfaceTintColor: const Color(0x00000000),
            scrolledUnderElevation: 0,
            // Indicador de conexion fijo bajo la barra (IND-01).
            bottom: const ConnectionIndicatorBar(onColor: true),
            actions: [
              IconButton(
                tooltip: l10n.pokemonCardOpen,
                icon: const Icon(Icons.style),
                onPressed: () =>
                    Navigator.of(context).push(pokemonCardRoute(detail)),
              ),
              IconButton(
                tooltip: l10n.share,
                icon: const Icon(Icons.share),
                onPressed: () => ref.read(shareTextProvider)(
                  shareText(l10n, detail.pokemon),
                ),
              ),
              ?widget.action?.call(detail.pokemon),
            ],
          ),
          SliverToBoxAdapter(
            child: DetailHeader(
              detail: detail,
              heroTag: widget.heroTag,
              showShiny: _showShiny,
              onToggleShiny: () => setState(() => _showShiny = !_showShiny),
              onSelectForm: (form) => _open(form.id, replace: true),
            ),
          ),
          SliverToBoxAdapter(child: _syncNotice(detail, sync)),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabsHeader(
              tabBar: _tabBar(context),
              background: background,
            ),
          ),
          // Solo se construye la pestana activa; Movimientos sigue perezosa.
          switch (_tabs.index) {
            0 => SliverToBoxAdapter(child: DetailsTab(detail: detail)),
            1 => MovesSliver(detail: detail),
            2 => SliverToBoxAdapter(child: StatsSection(detail: detail)),
            _ => SliverToBoxAdapter(
              child: EvolutionSection(detail: detail, onOpen: _open),
            ),
          },
          SliverToBoxAdapter(
            child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom),
          ),
        ],
      ),
    );
  }

  TabBar _tabBar(BuildContext context) {
    final l10n = context.l10n;
    const white = Color(0xFFFFFFFF);
    // En telefonos o con texto grande las 4 pestanas no caben: se desplazan.
    final scrollable =
        MediaQuery.sizeOf(context).width < 600 ||
        MediaQuery.textScalerOf(context).scale(1) > 1.2;
    return TabBar(
      controller: _tabs,
      isScrollable: scrollable,
      tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
      labelColor: white,
      unselectedLabelColor: white.withValues(alpha: 0.75),
      labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      unselectedLabelStyle: const TextStyle(fontSize: 15),
      dividerColor: const Color(0x00000000),
      indicatorSize: TabBarIndicatorSize.label,
      indicator: const UnderlineTabIndicator(
        borderSide: BorderSide(color: white, width: 3),
        borderRadius: BorderRadius.all(Radius.circular(2)),
        insets: EdgeInsets.symmetric(horizontal: 8),
      ),
      tabs: [
        Tab(height: 48, text: l10n.detailTabDetails),
        Tab(height: 48, text: l10n.moves),
        Tab(height: 48, text: l10n.detailTabStats),
        Tab(height: 48, text: l10n.evolutions),
      ],
    );
  }

  // Estado de la descarga sin tapar lo que ya se ve (IND-07).
  Widget _syncNotice(PokemonDetail detail, AsyncValue<void> sync) {
    final l10n = context.l10n;
    if (sync.isLoading && !detail.hasFullDetail) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.detailDownloading)),
          ],
        ),
      );
    }
    if (!sync.hasError) return const SizedBox.shrink();
    final text = detail.hasFullDetail
        ? l10n.detailUpdateFailed
        : l10n.detailMissingFull(_failureText(sync.error));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
          TextButton(onPressed: _retry, child: Text(l10n.retry)),
        ],
      ),
    );
  }

  // Ni siquiera el catalogo lo tiene (PA-02 sin conexion o con error).
  Widget _notStored(AsyncValue<void> sync) {
    if (sync.isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(context.l10n.detailDownloadingPokemon),
          ],
        ),
      );
    }
    return _message(
      context.l10n.detailNotStored(_failureText(sync.error)),
      onRetry: _retry,
    );
  }

  Widget _message(String text, {required VoidCallback onRetry}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
          ],
        ),
      ),
    );
  }

  String _failureText(Object? error) => switch (error) {
    SyncFailure(kind: SyncFailureKind.network) =>
      context.l10n.connectToDownload,
    _ => failureMessage(context.l10n, error),
  };
}

/// Fila de pestanas fija bajo la barra, sobre el mismo color de fondo.
class _TabsHeader extends SliverPersistentHeaderDelegate {
  _TabsHeader({required this.tabBar, required this.background});

  final TabBar tabBar;
  final Color background;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      ColoredBox(color: background, child: tabBar);

  @override
  bool shouldRebuild(_TabsHeader oldDelegate) => true;
}
