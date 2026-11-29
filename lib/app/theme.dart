import 'package:material_ui/material_ui.dart';

/// Rojo Pokedex: semilla del tema general (RF-COM-06).
const appSeedColor = Color(0xFFD32F2F);

ThemeData buildAppTheme(Brightness brightness, {Color seed = appSeedColor}) =>
    ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: brightness,
      ),
    );

/// Color representativo de cada tipo; un tipo nuevo usa el de la app.
const _typeColors = {
  'normal': Color(0xFFA8A77A),
  'fire': Color(0xFFEE8130),
  'water': Color(0xFF6390F0),
  'electric': Color(0xFFF7D02C),
  'grass': Color(0xFF7AC74C),
  'ice': Color(0xFF96D9D6),
  'fighting': Color(0xFFC22E28),
  'poison': Color(0xFFA33EA1),
  'ground': Color(0xFFE2BF65),
  'flying': Color(0xFFA98FF3),
  'psychic': Color(0xFFF95587),
  'bug': Color(0xFFA6B91A),
  'rock': Color(0xFFB6A136),
  'ghost': Color(0xFF735797),
  'dragon': Color(0xFF6F35FC),
  'dark': Color(0xFF705746),
  'steel': Color(0xFFB7B7CE),
  'fairy': Color(0xFFD685AD),
};

Color typeSeedColor(String typeName) => _typeColors[typeName] ?? appSeedColor;

final _schemes = <(String, Brightness), ColorScheme>{};

/// Esquema derivado del color del tipo (RF-CAT-07). Sus pares
/// container/onContainer cumplen contraste AA; se calcula una vez por tipo.
ColorScheme typeColorScheme(String typeName, Brightness brightness) =>
    _schemes[(typeName, brightness)] ??= ColorScheme.fromSeed(
      seedColor: typeSeedColor(typeName),
      brightness: brightness,
    );

/// Tema de la app tenido con el tipo principal del Pokemon (detalle, carta).
ThemeData pokemonTheme(ThemeData base, List<String> typeNames) {
  if (typeNames.isEmpty) return base;
  return base.copyWith(
    colorScheme: typeColorScheme(typeNames.first, base.brightness),
  );
}
