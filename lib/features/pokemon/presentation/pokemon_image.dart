import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/image_dependencies.dart';

/// Imagen de un Pokemon: primero la copia local; si no hay, la red; si
/// tampoco, [fallback] (OF-08, PA-10).
class PokemonImage extends ConsumerWidget {
  const PokemonImage({
    super.key,
    required this.url,
    required this.cacheWidth,
    required this.semanticLabel,
    required this.placeholder,
    required this.fallback,
  });

  final String? url;
  final int cacheWidth;
  final String semanticLabel;
  final Widget placeholder;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = this.url;
    if (url == null || url.isEmpty) return fallback;
    return switch (ref.watch(localImagePathProvider(url))) {
      AsyncData(value: final path?) => Image.file(
        File(path),
        fit: BoxFit.contain,
        cacheWidth: cacheWidth,
        semanticLabel: semanticLabel,
        errorBuilder: (_, _, _) => fallback,
      ),
      AsyncLoading() => placeholder,
      // No se pudo guardar: se intenta mostrar desde la red sin copia local.
      _ => Image.network(
        url,
        fit: BoxFit.contain,
        cacheWidth: cacheWidth,
        semanticLabel: semanticLabel,
        // El espacio se mantiene estable durante la carga y ante fallos offline.
        frameBuilder: (context, child, frame, loaded) =>
            frame != null || loaded ? child : placeholder,
        errorBuilder: (_, _, _) => fallback,
      ),
    };
  }
}
