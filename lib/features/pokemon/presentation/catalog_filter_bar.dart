import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../domain/catalog_query.dart';
import '../domain/pokemon.dart';
import 'catalog_query_controller.dart';

const catalogSearchFieldKey = Key('catalog-search');
const catalogTypeMenuKey = Key('catalog-type-menu');
const catalogGenerationMenuKey = Key('catalog-generation-menu');
const catalogAbilityFieldKey = Key('catalog-ability-field');
const catalogSortMenuKey = Key('catalog-sort-menu');
const catalogDirectionButtonKey = Key('catalog-direction');

/// Buscador, filtros por tipo y generacion y orden (RF-CAT-03, RF-FIL-01, RF-FIL-03).
class CatalogFilterBar extends ConsumerStatefulWidget {
  const CatalogFilterBar({super.key});

  @override
  ConsumerState<CatalogFilterBar> createState() => _CatalogFilterBarState();
}

class _CatalogFilterBarState extends ConsumerState<CatalogFilterBar> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    // La pagina solo crea esta barra cuando la consulta ya se restauro.
    _search = TextEditingController(
      text: ref.read(catalogQueryProvider).requireValue.search,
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
    ref.listen(catalogQueryProvider, (previous, next) {
      final search = next.value?.search;
      if (search != null &&
          search.isEmpty &&
          (previous?.value?.search.isNotEmpty ?? false) &&
          _search.text.isNotEmpty) {
        _search.clear();
      }
    });
    final query = ref.watch(catalogQueryProvider).requireValue;
    final controller = ref.read(catalogQueryProvider.notifier);
    final types = ref.watch(catalogTypesProvider).value ?? const [];
    final generations = ref.watch(catalogGenerationsProvider).value ?? const [];
    final abilities = ref.watch(catalogAbilitiesProvider).value ?? const [];
    final l10n = context.l10n;
    final directionLabel = query.descending
        ? l10n.sortDescending
        : l10n.sortAscending;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // En telefonos dos menus por fila; en pantallas anchas todos en una.
          final menuWidth = constraints.maxWidth >= 720
              ? 200.0
              : (constraints.maxWidth - 8) / 2;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: catalogSearchFieldKey,
                controller: _search,
                onChanged: controller.updateSearch,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  labelText: l10n.searchByName,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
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
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Menu<int?>(
                    key: catalogTypeMenuKey,
                    width: menuWidth,
                    label: l10n.filterType,
                    value: query.typeId,
                    onChanged: controller.setType,
                    options: [
                      (null, l10n.allTypes),
                      for (final type in types)
                        (type.id, typeLabel(l10n, type)),
                    ],
                  ),
                  _Menu<int?>(
                    key: catalogGenerationMenuKey,
                    width: menuWidth,
                    label: l10n.filterGeneration,
                    value: query.generationId,
                    onChanged: controller.setGeneration,
                    options: [
                      (null, l10n.allGenerations),
                      for (final generation in generations)
                        (generation.id, generationLabel(generation)),
                    ],
                  ),
                  _AbilityFilter(
                    width: menuWidth,
                    abilities: abilities,
                    selectedId: query.abilityId,
                    onChanged: controller.setAbility,
                  ),
                  _Menu<CatalogSort>(
                    key: catalogSortMenuKey,
                    width: menuWidth,
                    label: l10n.sortBy,
                    value: query.sort,
                    onChanged: (sort) {
                      if (sort != null) controller.setSort(sort);
                    },
                    options: [
                      (CatalogSort.number, l10n.sortNumber),
                      (CatalogSort.name, l10n.sortName),
                      (CatalogSort.baseStatTotal, l10n.sortBaseTotal),
                    ],
                  ),
                  IconButton(
                    key: catalogDirectionButtonKey,
                    tooltip: directionLabel,
                    icon: Icon(
                      query.descending
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      // El tooltip es una pista; el lector necesita la etiqueta.
                      semanticLabel: directionLabel,
                    ),
                    onPressed: controller.toggleDescending,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Menu<T> extends StatelessWidget {
  const _Menu({
    super.key,
    required this.width,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final double width;
  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    // Si el valor guardado ya no existe en las opciones, se muestra "todos".
    final selected = options.any((option) => option.$1 == value)
        ? value
        : options.first.$1;
    return SizedBox(
      width: width,
      child: Semantics(
        label: label,
        child: DropdownButton<T>(
          isExpanded: true,
          value: selected,
          onChanged: onChanged,
          items: [
            for (final (optionValue, text) in options)
              DropdownMenuItem<T>(
                value: optionValue,
                child: Text(text, overflow: TextOverflow.ellipsis),
              ),
          ],
        ),
      ),
    );
  }
}

/// Filtro por habilidad (RF-FIL-02): ~300 opciones no caben en un menu, asi que
/// se escribe y se elige; elegida, queda como chip que se puede quitar.
class _AbilityFilter extends StatelessWidget {
  const _AbilityFilter({
    required this.width,
    required this.abilities,
    required this.selectedId,
    required this.onChanged,
  });

  final double width;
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
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: InputChip(
          label: Text(l10n.abilityChip(name), overflow: TextOverflow.ellipsis),
          onDeleted: () => onChanged(null),
          deleteButtonTooltipMessage: l10n.removeAbilityFilter,
        ),
      );
    }
    return SizedBox(
      width: width,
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
