import 'package:pokedex/core/domain/offline_image_store.dart';

/// Sin copias locales salvo las de [paths]: las imagenes salen de la red o
/// del respaldo, como antes de guardar en disco.
class FakeImageStore implements OfflineImageStore {
  FakeImageStore([this.paths = const {}]);

  final Map<String, String> paths;
  final requested = <String>[];

  @override
  Future<String?> resolve(String url) async {
    requested.add(url);
    return paths[url];
  }
}
