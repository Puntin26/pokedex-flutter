/// Imagenes guardadas en el dispositivo para verlas sin conexion (OF-08, PS-08).
abstract interface class OfflineImageStore {
  /// Ruta local de la imagen de [url]. Si no esta guardada, intenta
  /// descargarla y guardarla; devuelve null si no se pudo (se usa el respaldo).
  Future<String?> resolve(String url);
}
