import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/image_dependencies.dart';
import 'package:pokedex/features/pokemon/domain/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/pokemon_card.dart';
import 'package:pokedex/features/pokemon/presentation/pokemon_image.dart';
import 'package:pokedex/features/pokemon/presentation/type_chip.dart';

import 'support/fake_image_store.dart';
import 'support/l10n.dart';

Pokemon pokemon({String? imageUrl, bool twoTypes = true}) => Pokemon(
  id: 10001,
  nationalNumber: 1,
  name: 'bulbasaur',
  imageUrl: imageUrl,
  updatedAt: DateTime.utc(2026, 11, 15),
  types: [
    const PokemonTypeSlot(type: PokemonType(id: 12, name: 'grass'), slot: 1),
    if (twoTypes)
      const PokemonTypeSlot(type: PokemonType(id: 4, name: 'poison'), slot: 2),
  ],
);

// Sin copia local la tarjeta recurre a la red, como antes de la Fase 5.
Widget scoped(Widget child, [FakeImageStore? store]) => ProviderScope(
  overrides: [
    offlineImageStoreProvider.overrideWithValue(store ?? FakeImageStore()),
  ],
  child: child,
);

void main() {
  cardLayoutTests();
  testWidgets('Carga la imagen desde HTTP local sin cambiar el espacio', (
    tester,
  ) async {
    late HttpServer server;
    late HttpClient client;
    await tester.runAsync(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        request.response.add(
          base64Decode(
            'R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7',
          ),
        );
        await request.response.close();
      });
      client = _LocalImageHttpOverrides().createHttpClient(null);
    });
    debugNetworkImageHttpClientProvider = () => client;
    addTearDown(() async {
      debugNetworkImageHttpClientProvider = null;
      client.close(force: true);
      await server.close(force: true);
    });
    await tester.pumpWidget(
      scoped(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PokemonCard(
              pokemon: pokemon(
                imageUrl: 'http://127.0.0.1:${server.port}/image.gif',
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    final cardSize = tester.getSize(find.byType(PokemonCard));
    for (var attempt = 0; attempt < 50; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
      if (find.byType(RawImage).evaluate().isNotEmpty) break;
    }
    expect(tester.widget<RawImage>(find.byType(RawImage)).image, isNotNull);
    expect(find.text('Sin imagen'), findsNothing);
    expect(tester.getSize(find.byType(PokemonCard)), cardSize);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Con copia local usa el archivo, no la red (OF-08)', (
    tester,
  ) async {
    const url = 'https://example.com/artwork/1.png';
    final store = FakeImageStore({url: '/datos/images/bulbasaur'});
    await tester.pumpWidget(
      scoped(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PokemonCard(pokemon: pokemon(imageUrl: url)),
          ),
        ),
        store,
      ),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image)).image;
    final file = (image as ResizeImage).imageProvider as FileImage;
    expect(file.file.path, '/datos/images/bulbasaur');
    expect(store.requested, [url]);
    expect(find.bySemanticsLabel('Imagen de bulbasaur'), findsOneWidget);
  });

  testWidgets('Muestra numero nacional, nombre, ambos tipos e imagen ausente', (
    tester,
  ) async {
    await tester.pumpWidget(
      scoped(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: PokemonCard(pokemon: pokemon())),
        ),
      ),
    );
    expect(find.text('#001'), findsOneWidget);
    expect(find.text('#10001'), findsNothing);
    // El tipo lleva icono ademas del nombre.
    expect(find.byIcon(Icons.eco), findsOneWidget);
    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(find.text('Planta'), findsOneWidget);
    expect(find.text('Veneno'), findsOneWidget);
    expect(find.text('Sin imagen'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('Una URL que falla muestra respaldo sin perder los datos', (
    tester,
  ) async {
    // flutter_test responde HTTP 400, sin hacer solicitudes a Internet.
    await tester.pumpWidget(
      scoped(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PokemonCard(
              pokemon: pokemon(imageUrl: 'https://example.com/missing.png'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sin imagen'), findsOneWidget);
    expect(find.text('Bulbasaur'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Un tipo y texto grande caben en una pantalla estrecha', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      scoped(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: ListView(
                children: [PokemonCard(pokemon: pokemon(twoTypes: false))],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(TypeBadge), findsOneWidget);
    expect(find.text('Planta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

// Permite solo a esta prueba usar su servidor HTTP de loopback.
class _LocalImageHttpOverrides extends HttpOverrides {}

void cardLayoutTests() {
  testWidgets('El fondo de color ocupa todo el ancho y contiene corazon e '
      'imagen', (tester) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const heartKey = Key('heart');
    await tester.pumpWidget(
      scoped(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                PokemonCard(
                  pokemon: pokemon(twoTypes: false),
                  trailing: IconButton(
                    key: heartKey,
                    onPressed: () {},
                    icon: const Icon(Icons.favorite_border),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final cardFinder = find.byType(PokemonCard);
    final background = tester.getRect(
      find.descendant(of: cardFinder, matching: find.byType(Material)).first,
    );
    // 400 de pantalla menos 8 de margen por lado.
    expect(background.width, 384);
    final heart = tester.getRect(find.byKey(heartKey));
    final image = tester.getRect(
      find.descendant(of: cardFinder, matching: find.byType(PokemonImage)),
    );
    // El corazon queda dentro del color y la imagen no lo tapa.
    expect(background.contains(heart.topLeft), isTrue);
    expect(background.contains(heart.bottomRight), isTrue);
    expect(heart.overlaps(image), isFalse);
    // La imagen va dentro del margen derecho y sobresale solo por arriba.
    expect(image.right, lessThanOrEqualTo(background.right - 12));
    expect(image.top, background.top - 16);
    expect(tester.takeException(), isNull);
  });
}
