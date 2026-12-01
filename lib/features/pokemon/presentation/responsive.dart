import 'package:material_ui/material_ui.dart';

/// Ancho que ocupa cada columna de tarjetas en pantallas anchas.
const cardColumnWidth = 360.0;
const maxCardColumns = 4;

/// Columnas para un ancho dado: 1 en telefonos, hasta 4 en tablets/escritorio.
int cardColumnsFor(double width) =>
    (width / cardColumnWidth).floor().clamp(1, maxCardColumns);

/// Lista de tarjetas responsiva (RF-CAT-06). Es una lista perezosa de filas:
/// cada fila crece con su contenido, asi el texto al 200 % no se recorta como
/// pasaria con celdas de alto fijo (RNF-ACC-04, RNF-REN-01).
class ResponsiveCardList extends StatelessWidget {
  const ResponsiveCardList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.header,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  // Va arriba de las tarjetas y se desplaza con ellas (titulo, buscador).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    final offset = header == null ? 0 : 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = cardColumnsFor(constraints.maxWidth);
        final rows = (itemCount / columns).ceil();
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: rows + offset,
          itemBuilder: (context, index) {
            if (header != null && index == 0) return header;
            final row = index - offset;
            if (columns == 1) return itemBuilder(context, row);
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var column = 0; column < columns; column++)
                  Expanded(
                    child: row * columns + column < itemCount
                        ? itemBuilder(context, row * columns + column)
                        : const SizedBox.shrink(),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Limita el ancho del contenido y lo centra: en pantallas anchas las lineas
/// largas se leen mal.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({super.key, this.maxWidth = 840, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
