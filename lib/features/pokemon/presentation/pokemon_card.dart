import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/pokemon.dart';
import 'catalog_filter_bar.dart' show typeLabel;
import 'pokemon_image.dart';

class PokemonCard extends StatelessWidget {
  const PokemonCard({
    super.key,
    required this.pokemon,
    this.trailing,
    this.onTap,
    this.heroTag,
  });

  final Pokemon pokemon;
  // Accion al final de la tarjeta (el corazon); la compone quien la usa.
  final Widget? trailing;
  // Abre el detalle; la imagen vuela con Hero si hay etiqueta (RF-COM-02).
  final VoidCallback? onTap;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final image = SizedBox(width: 88, height: 88, child: _image(l10n));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              heroTag == null ? image : Hero(tag: heroTag!, child: image),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#${pokemon.nationalNumber}'),
                    Text(
                      pokemon.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final type in pokemon.types)
                          Chip(label: Text(typeLabel(l10n, type.type))),
                      ],
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _image(AppLocalizations l10n) => PokemonImage(
    url: pokemon.imageUrl,
    cacheWidth: 176,
    semanticLabel: l10n.imageOf(pokemon.name),
    placeholder: Center(
      child: Icon(
        Icons.image_outlined,
        size: 32,
        semanticLabel: l10n.loadingImage,
      ),
    ),
    fallback: _missingImage(l10n),
  );

  Widget _missingImage(AppLocalizations l10n) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.image_not_supported_outlined, size: 32),
            Text(l10n.missingImage),
          ],
        ),
      ),
    );
  }
}
