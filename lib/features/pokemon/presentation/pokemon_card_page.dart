import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/share_provider.dart';
import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../domain/pokemon_detail.dart';
import 'catalog_filter_bar.dart' show typeLabel;
import 'detail_labels.dart';
import 'pokemon_image.dart';
import 'type_chip.dart';

/// Tamano de diseno de la carta (proporcion 5:7 de una carta real).
const pokemonCardSize = Size(320, 448);

/// La imagen sale a 3x: nitida en pantallas de alta densidad.
const pokemonCardPixelRatio = 3.0;

Route<void> pokemonCardRoute(PokemonDetail detail) =>
    MaterialPageRoute<void>(builder: (_) => PokemonCardPage(detail: detail));

/// Vista previa de la "Pokemon Card" y boton para compartirla como imagen
/// (RF-COM-01).
class PokemonCardPage extends ConsumerStatefulWidget {
  const PokemonCardPage({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  ConsumerState<PokemonCardPage> createState() => _PokemonCardPageState();
}

class _PokemonCardPageState extends ConsumerState<PokemonCardPage> {
  final _boundary = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final pokemon = widget.detail.pokemon;
    setState(() => _sharing = true);
    try {
      final png = await _capturePng();
      await ref.read(shareImageProvider)(
        png,
        'pokemon-card-${pokemon.name}.png',
        shareText(l10n, pokemon),
      );
    } catch (error) {
      // Sin la imagen no hay nada que compartir: se avisa y se puede reintentar.
      debugPrint('Pokemon Card: no se pudo compartir: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.pokemonCardError)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<Uint8List> _capturePng() async {
    final boundary =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pokemonCardPixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('PNG vacio');
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pokemon = widget.detail.pokemon;
    // La carta y su pantalla toman el color del tipo principal (RF-CAT-07).
    return Theme(
      data: pokemonTheme(Theme.of(context), [
        for (final slot in pokemon.types) slot.type.name,
      ]),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.pokemonCardTitle)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // La carta se escala para caber; la imagen sale siempre igual.
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: pokemonCardSize.width,
                    maxHeight: pokemonCardSize.height,
                  ),
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _boundary,
                      child: PokemonTradingCard(detail: widget.detail),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: FilledButton.icon(
                  onPressed: _sharing ? null : _share,
                  icon: _sharing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share),
                  label: Text(l10n.pokemonCardShare),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La carta en si: un dibujo de tamano fijo que se convierte en imagen.
class PokemonTradingCard extends StatelessWidget {
  const PokemonTradingCard({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pokemon = detail.pokemon;
    final name = displayName(pokemon.name);
    final types = pokemon.types.map((slot) => typeLabel(l10n, slot.type));
    final total =
        pokemon.baseStatTotal ??
        (detail.stats.isEmpty
            ? null
            : detail.stats.fold<int>(0, (sum, stat) => sum + stat.baseValue));
    final facts = [
      if (total != null) l10n.shareBaseTotal(total),
      '${l10n.height}: ${formatHeight(pokemon.height)}',
      '${l10n.weight}: ${formatWeight(pokemon.weight)}',
    ];
    // Es una imagen de tamano fijo: el texto del sistema no la deforma; el
    // lector de pantalla recibe todo en una etiqueta.
    return Semantics(
      label: l10n.pokemonCardSemantics(
        name,
        types.join(', '),
        facts.join('. '),
      ),
      excludeSemantics: true,
      child: MediaQuery.withNoTextScaling(
        child: SizedBox.fromSize(
          size: pokemonCardSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.primary, width: 6),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: DefaultTextStyle(
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: colors.onPrimaryContainer,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '#${pokemon.nationalNumber.toString().padLeft(3, '0')}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: PokemonImage(
                            url: pokemon.imageUrl,
                            cacheWidth: 600,
                            semanticLabel: l10n.imageOf(name),
                            placeholder: const Center(
                              child: Icon(Icons.catching_pokemon, size: 64),
                            ),
                            fallback: const Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 64,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final slot in pokemon.types)
                          TypeChip(type: slot.type, compact: true),
                      ],
                    ),
                    for (final fact in facts) Text(fact),
                    const SizedBox(height: 4),
                    Text(
                      l10n.pokemonCardFooter,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
