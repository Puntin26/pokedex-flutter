import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/catalog_query.dart';
import '../domain/pokemon.dart';
import 'catalog_query_controller.dart';
import 'type_chip.dart';

const catalogSearchFieldKey = Key('catalog-search');
const catalogGenerationsButtonKey = Key('catalog-generations');
const catalogSortButtonKey = Key('catalog-sort');
const catalogFiltersButtonKey = Key('catalog-filters');
const catalogAbilityFieldKey = Key('catalog-ability-field');
const catalogDirectionButtonKey = Key('catalog-direction');

/// Orden del catalogo; Favoritos agrega primero "agregados recientemente".
const catalogSorts = [
  CatalogSort.number,
  CatalogSort.name,
  CatalogSort.baseStatTotal,
];

String sortLabel(AppLocalizations l10n, CatalogSort sort) => switch (sort) {
  CatalogSort.number => l10n.sortNumber,
  CatalogSort.name => l10n.sortName,
  CatalogSort.baseStatTotal => l10n.sortBaseTotal,
  CatalogSort.favoritedAt => l10n.sortFavoritedAt,
};

/// Buscador redondeado de una lista (RF-CAT-03); [queryProvider] dice si
/// busca en el catalogo o en los favoritos.
class CatalogSearchField extends ConsumerStatefulWidget {
  const CatalogSearchField({super.key, required this.queryProvider, this.hint});

  final CatalogQueryProvider queryProvider;

  /// Texto de ayuda; por defecto, el del catalogo.
  final String? hint;

  @override
  ConsumerState<CatalogSearchField> createState() => _CatalogSearchFieldState();
}

class _CatalogSearchFieldState extends ConsumerState<CatalogSearchField> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    // La pagina solo crea el campo cuando la consulta ya se restauro.
    _search = TextEditingController(
      text: ref.read(widget.queryProvider).requireValue.search,
    )..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // "Limpiar filtros" se pulsa fuera de este widget: vacia tambien el campo.
    ref.listen(widget.queryProvider, (previous, next) {
      final search = next.value?.search;
      if (search != null &&
          search.isEmpty &&
          (previous?.value?.search.isNotEmpty ?? false) &&
          _search.text.isNotEmpty) {
        _search.clear();
      }
    });
    final controller = ref.read(widget.queryProvider.notifier);
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    // Gris claro de la referencia en tema claro; en oscuro, el contenedor.
    final fill = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFF2F2F2)
        : scheme.surfaceContainerHighest;
    return TextField(
      key: catalogSearchFieldKey,
      controller: _search,
      onChanged: controller.updateSearch,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint ?? l10n.catalogSearchHint,
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        filled: true,
        fillColor: fill,
        prefixIcon: Icon(Icons.search, color: scheme.onSurface),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        suffixIcon: _search.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.clearSearch,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _search.clear();
                  controller.clearSearch();
                },
              ),
      ),
    );
  }
}

/// Generaciones, orden y filtros (RF-FIL-01..03): cada icono abre su hoja.
/// Un punto en el icono avisa que ese filtro esta activo.
class CatalogActions extends ConsumerWidget {
  const CatalogActions({
    super.key,
    required this.queryProvider,
    this.sorts = catalogSorts,
    this.iconColor,
  });

  final CatalogQueryProvider queryProvider;
  final List<CatalogSort> sorts;

  /// Color de iconos y del punto de "activo" (blanco sobre una barra de color).
  final Color? iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(queryProvider).value;
    final l10n = context.l10n;
    Widget action({
      required Key key,
      required IconData icon,
      required String label,
      required bool active,
      required WidgetBuilder sheet,
    }) {
      final semantic = active ? l10n.filterActive(label) : label;
      return IconButton(
        key: key,
        tooltip: label,
        color: iconColor,
        icon: Badge(
          isLabelVisible: active,
          smallSize: 8,
          backgroundColor: iconColor,
          child: Icon(icon, semanticLabel: semantic),
        ),
        onPressed: query == null
            ? null
            : () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                showDragHandle: true,
                builder: sheet,
              ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        action(
          key: catalogGenerationsButtonKey,
          icon: Icons.apps,
          label: l10n.filterGeneration,
          active: query?.generationId != null,
          sheet: (_) => _GenerationSheet(queryProvider),
        ),
        action(
          key: catalogSortButtonKey,
          icon: Icons.swap_vert,
          label: l10n.sortBy,
          active: false,
          sheet: (_) => _SortSheet(queryProvider, sorts),
        ),
        action(
          key: catalogFiltersButtonKey,
          icon: Icons.tune,
          label: l10n.filters,
          active: query?.typeId != null || query?.abilityId != null,
          sheet: (_) => _FiltersSheet(queryProvider),
        ),
      ],
    );
  }
}

/// Contenido de una hoja: titulo y lista desplazable que respeta el teclado.
class _Sheet extends StatelessWidget {
  const _Sheet({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      // Tres cuartos del espacio que da la hoja; el resto deja ver la lista.
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Una opcion de lista marcada si esta elegida (no solo por color).
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    selected: selected,
    trailing: selected ? const Icon(Icons.check) : null,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    onTap: onTap,
  );
}

class _GenerationSheet extends ConsumerWidget {
  const _GenerationSheet(this.queryProvider);

  final CatalogQueryProvider queryProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(queryProvider).requireValue;
    final generations = ref.watch(catalogGenerationsProvider).value ?? const [];
    final l10n = context.l10n;
    void choose(int? id) {
      ref.read(queryProvider.notifier).setGeneration(id);
      Navigator.of(context).pop();
    }

    // Si la generacion guardada ya no existe, se marca "todas".
    final selected = generations.any((item) => item.id == query.generationId)
        ? query.generationId
        : null;
    return _Sheet(
      title: l10n.filterGeneration,
      children: [
        _Option(
          label: l10n.allGenerations,
          selected: selected == null,
          onTap: () => choose(null),
        ),
        for (final generation in generations)
          _Option(
            label: generationLabel(generation),
            selected: selected == generation.id,
            onTap: () => choose(generation.id),
          ),
      ],
    );
  }
}

class _SortSheet extends ConsumerWidget {
  const _SortSheet(this.queryProvider, this.sorts);

  final CatalogQueryProvider queryProvider;
  final List<CatalogSort> sorts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(queryProvider).requireValue;
    final controller = ref.read(queryProvider.notifier);
    final l10n = context.l10n;
    final directionLabel = query.descending
        ? l10n.sortDescending
        : l10n.sortAscending;
    return _Sheet(
      title: l10n.sortBy,
      children: [
        for (final sort in sorts)
          _Option(
            label: sortLabel(l10n, sort),
            selected: query.sort == sort,
            onTap: () => controller.setSort(sort),
          ),
        const Divider(),
        ListTile(
          key: catalogDirectionButtonKey,
          leading: Icon(
            query.descending ? Icons.arrow_downward : Icons.arrow_upward,
          ),
          title: Text(directionLabel),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onTap: controller.toggleDescending,
        ),
      ],
    );
  }
}

class _FiltersSheet extends ConsumerWidget {
  const _FiltersSheet(this.queryProvider);

  final CatalogQueryProvider queryProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(queryProvider).requireValue;
    final controller = ref.read(queryProvider.notifier);
    final types = ref.watch(catalogTypesProvider).value ?? const [];
    final abilities = ref.watch(catalogAbilitiesProvider).value ?? const [];
    final l10n = context.l10n;
    final selectedType = types.any((type) => type.id == query.typeId)
        ? query.typeId
        : null;
    return _Sheet(
      title: l10n.filters,
      children: [
        Text(l10n.filterType, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoiceChip(
              label: Text(l10n.allTypes),
              selected: selectedType == null,
              onSelected: (_) => controller.setType(null),
            ),
            for (final type in types)
              ChoiceChip(
                avatar: Icon(typeIcon(type.name), size: 18),
                label: Text(typeLabel(l10n, type)),
                selected: selectedType == type.id,
                onSelected: (_) => controller.setType(type.id),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.filterAbility, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        _AbilityFilter(
          abilities: abilities,
          selectedId: query.abilityId,
          onChanged: controller.setAbility,
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            icon: const Icon(Icons.filter_alt_off),
            label: Text(l10n.clearFilters),
            onPressed: () {
              controller.clearFilters();
              Navigator.of(context).pop();
            },
          ),
        ),
      ],
    );
  }
}

/// Filtro por habilidad (RF-FIL-02): ~300 opciones no caben en un menu, asi que
/// se escribe y se elige; elegida, queda como chip que se puede quitar.
class _AbilityFilter extends StatelessWidget {
  const _AbilityFilter({
    required this.abilities,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Ability> abilities;
  final int? selectedId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final id = selectedId;
    final l10n = context.l10n;
    if (id != null) {
      final selected = abilities.where((ability) => ability.id == id);
      final name = selected.isEmpty
          ? l10n.abilitySelected
          : abilityLabel(selected.first);
      return Align(
        alignment: Alignment.centerLeft,
        child: InputChip(
          label: Text(l10n.abilityChip(name), overflow: TextOverflow.ellipsis),
          onDeleted: () => onChanged(null),
          deleteButtonTooltipMessage: l10n.removeAbilityFilter,
        ),
      );
    }
    return SizedBox(
      child: Autocomplete<Ability>(
        displayStringForOption: abilityLabel,
        optionsBuilder: (value) {
          final term = value.text.trim().toLowerCase().replaceAll(
            RegExp(r'\s+'),
            '-',
          );
          if (term.isEmpty) return const Iterable<Ability>.empty();
          return abilities.where((ability) => ability.name.contains(term));
        },
        onSelected: (ability) => onChanged(ability.id),
        fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
            TextField(
              key: catalogAbilityFieldKey,
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                labelText: l10n.filterAbility,
                prefixIcon: const Icon(Icons.auto_awesome),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
      ),
    );
  }
}

/// "thick-fat" -> "Thick fat".
String abilityLabel(Ability ability) =>
    _capitalize(ability.name.replaceAll('-', ' '));

/// "grass" -> "Planta" / "Grass"; un tipo nuevo se muestra con su nombre.
String typeLabel(AppLocalizations l10n, PokemonType type) =>
    _capitalize(l10n.typeName(type.name));

/// "generation-ii" + "johto" -> "Gen II · Johto".
String generationLabel(Generation generation) {
  final numeral = generation.name.split('-').last.toUpperCase();
  final region = generation.regionName;
  return region == null
      ? 'Gen $numeral'
      : 'Gen $numeral · ${_capitalize(region)}';
}

String _capitalize(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);
