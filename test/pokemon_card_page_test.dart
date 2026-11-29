import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/image_dependencies.dart';
import 'package:pokedex/app/share_provider.dart';
import 'package:pokedex/features/pokemon/domain/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/presentation/pokemon_card_page.dart';

import 'support/fake_image_store.dart';
import 'support/l10n.dart';

PokemonDetail pikachu() => PokemonDetail(
  pokemon: Pokemon(
    id: 25,
    nationalNumber: 25,
    name: 'pikachu',
    imageUrl: 'https://example.com/25.png',
    height: 4,
    weight: 60,
    baseStatTotal: 320,
    updatedAt: DateTime.utc(2026),
    types: const [
      PokemonTypeSlot(type: PokemonType(id: 13, name: 'electric'), slot: 1),
    ],
  ),
  abilities: const [],
  stats: const [],
  eggGroups: const [],
  evolutionMembers: const [],
  evolutions: const [],
  forms: const [],
  versionGroups: const [],
);

class SharedImage {
  SharedImage(this.png, this.fileName, this.text);

  final Uint8List png;
  final String fileName;
  final String text;
}

// toImage y toByteData trabajan fuera del reloj falso: se deja correr el tiempo
// real de a poco hasta que se cumpla la condicion.
Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(done(), isTrue, reason: 'La pantalla no alcanzo el estado esperado.');
}

void main() {
  late List<SharedImage> shared;

  setUp(() => shared = []);

  Future<void> mount(
    WidgetTester tester, {
    ShareImage? share,
    double width = 400,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          offlineImageStoreProvider.overrideWithValue(FakeImageStore()),
          shareImageProvider.overrideWithValue(
            share ??
                (png, fileName, text) async =>
                    shared.add(SharedImage(png, fileName, text)),
          ),
        ],
        child: localizedApp(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: PokemonCardPage(detail: pikachu()),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('Muestra la carta con nombre, numero, tipo y datos', (
    tester,
  ) async {
    await mount(tester);

    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('#025'), findsOneWidget);
    expect(find.text('Eléctrico'), findsOneWidget);
    expect(find.text('Total base: 320'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^Pokémon Card de Pikachu: Eléctrico\.')),
      findsOneWidget,
    );
  });

  testWidgets('Comparte la carta como PNG (RF-COM-01)', (tester) async {
    await mount(tester);

    await tester.tap(find.text('Compartir imagen'));
    await pumpUntil(tester, () => shared.isNotEmpty);

    final image = shared.single;
    // Firma PNG: 89 50 4E 47.
    expect(image.png.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    expect(image.fileName, 'pokemon-card-pikachu.png');
    expect(image.text, contains('#25 Pikachu'));
    // Tamano real de la imagen: carta de diseno a 3x (bytes 16-23 del PNG).
    final header = ByteData.sublistView(image.png, 16, 24);
    expect(header.getUint32(0), (pokemonCardSize.width * 3).round());
    expect(header.getUint32(4), (pokemonCardSize.height * 3).round());
  });

  testWidgets('Si compartir falla avisa y permite reintentar', (tester) async {
    await mount(
      tester,
      share: (png, fileName, text) => Future.error(StateError('sin app')),
    );

    await tester.tap(find.text('Compartir imagen'));
    await pumpUntil(
      tester,
      () => find.text('No se pudo crear la imagen.').evaluate().isNotEmpty,
    );

    expect(find.text('No se pudo crear la imagen.'), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Compartir imagen'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('Pantalla estrecha y texto al 200 %: la carta se escala', (
    tester,
  ) async {
    await mount(tester, width: 280, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PokemonTradingCard)), pokemonCardSize);
    expect(find.text('Compartir imagen'), findsOneWidget);
  });
}
