import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/l10n.dart';
import '../domain/pokemon.dart';
import 'detail_labels.dart';
import 'pokeball_pattern.dart';
import 'pokemon_image.dart';
import 'type_chip.dart';

const _white = Color(0xFFFFFFFF);

/// Tarjeta horizontal del color del tipo principal: numero, nombre y tipos a
/// la izquierda; la imagen a la derecha sobresale por el borde superior.
class PokemonCard extends StatelessWidget {
  const PokemonCard({
    super.key,
    required this.pokemon,
    this.trailing,
    this.onTap,
    this.heroTag,
  });

  final Pokemon pokemon;
  // Accion junto al numero (el corazon); la compone quien la usa.
  final Widget? trailing;
  // Abre el detalle; la imagen vuela con Hero si hay etiqueta (RF-COM-02).
  final VoidCallback? onTap;
  final Object? heroTag;

  // Cuanto sobresale la imagen por encima de la tarjeta.
  static const _overhang = 16.0;
  static const _imageSize = 108.0;
  // Margen derecho de la imagen dentro del color.
  static const _imageRight = 12.0;
  // Espacio que la columna de texto deja libre para la imagen.
  static const _textRightPadding = _imageSize + _imageRight + 8;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final background = immersiveTypeColor(
      pokemon.types.isEmpty ? null : pokemon.types.first.type.name,
    );
    final text = Theme.of(context).textTheme;
    final image = SizedBox.square(dimension: _imageSize, child: _image(l10n));
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, _overhang + 6, 8, 6),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Un hijo sin posicion de Stack recibe restricciones flojas y se
          // encogeria al ancho del texto: se fuerza todo el ancho.
          SizedBox(
            width: double.infinity,
            child: Material(
              color: background,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  children: [
                    Positioned(
                      right: -24,
                      bottom: -30,
                      child: PokeballSilhouette(
                        size: 140,
                        color: _white.withValues(alpha: 0.12),
                      ),
                    ),
                    Positioned(
                      right: _textRightPadding,
                      top: 8,
                      child: DotPattern(color: _white.withValues(alpha: 0.15)),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: _imageSize - _overhang + 12,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          trailing == null ? 12 : 4,
                          _textRightPadding,
                          12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // El corazon va junto al numero: dentro del color y
                            // lejos de la imagen.
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    pokedexNumber(pokemon.nationalNumber),
                                    style: text.labelLarge?.copyWith(
                                      color: _white.withValues(alpha: 0.85),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (trailing != null)
                                  IconTheme(
                                    data: const IconThemeData(color: _white),
                                    child: trailing!,
                                  ),
                              ],
                            ),
                            Text(
                              displayName(pokemon.name),
                              style: text.headlineSmall?.copyWith(
                                color: _white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                for (final slot in pokemon.types)
                                  TypeBadge(type: slot.type),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Sobre la tarjeta pero sin tapar el toque: lo recibe el InkWell.
          Positioned(
            right: _imageRight,
            top: -_overhang,
            child: IgnorePointer(
              child: heroTag == null
                  ? image
                  : Hero(tag: heroTag!, child: image),
            ),
          ),
        ],
      ),
    );
  }

  Widget _image(AppLocalizations l10n) => PokemonImage(
    url: pokemon.imageUrl,
    cacheWidth: (_imageSize * 2).round(),
    semanticLabel: l10n.imageOf(pokemon.name),
    placeholder: Center(
      child: Icon(
        Icons.image_outlined,
        size: 32,
        color: _white.withValues(alpha: 0.85),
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
            const Icon(
              Icons.image_not_supported_outlined,
              size: 32,
              color: _white,
            ),
            Text(l10n.missingImage, style: const TextStyle(color: _white)),
          ],
        ),
      ),
    );
  }
}
