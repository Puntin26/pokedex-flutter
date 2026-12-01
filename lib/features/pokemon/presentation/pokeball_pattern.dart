import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Silueta de Pokebola (anillo, franja y boton) para decorar fondos.
/// Es solo decoracion: no entra al arbol de accesibilidad.
class PokeballSilhouette extends StatelessWidget {
  const PokeballSilhouette({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _PokeballPainter(color),
    ),
  );
}

class _PokeballPainter extends CustomPainter {
  _PokeballPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    final center = size.center(Offset.zero);
    final stroke = radius * 0.14;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius - stroke / 2, paint);
    // Franja horizontal interrumpida por el boton central.
    final button = radius * 0.32;
    final fill = Paint()..color = color;
    final band = Rect.fromCenter(
      center: center,
      width: radius * 2,
      height: stroke,
    );
    canvas.drawRect(
      Rect.fromLTRB(band.left, band.top, center.dx - button, band.bottom),
      fill,
    );
    canvas.drawRect(
      Rect.fromLTRB(center.dx + button, band.top, band.right, band.bottom),
      fill,
    );
    canvas.drawCircle(center, button, paint);
  }

  @override
  bool shouldRepaint(_PokeballPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Rejilla de puntos pequenos, como la textura de las tarjetas.
class DotPattern extends StatelessWidget {
  const DotPattern({
    super.key,
    required this.color,
    this.columns = 6,
    this.rows = 3,
    this.spacing = 9,
  });

  final Color color;
  final int columns;
  final int rows;
  final double spacing;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(columns * spacing, rows * spacing),
      painter: _DotsPainter(color, columns, rows, spacing),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color, this.columns, this.rows, this.spacing);

  final Color color;
  final int columns;
  final int rows;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final radius = math.max(1.0, spacing * 0.14);
    for (var row = 0; row < rows; row++) {
      for (var column = 0; column < columns; column++) {
        canvas.drawCircle(
          Offset((column + 0.5) * spacing, (row + 0.5) * spacing),
          radius,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.columns != columns ||
      oldDelegate.rows != rows ||
      oldDelegate.spacing != spacing;
}
