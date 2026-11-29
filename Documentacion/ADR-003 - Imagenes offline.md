# ADR-003: Imagenes offline

Estado: aceptada. Fecha: 29 de noviembre de 2026.

## Contexto

Las imagenes ya vistas deben poder verse sin conexion, tambien despues de reiniciar la app, y las que falten deben sustituirse por un respaldo (OF-08, PA-10). Hay que decidir que imagenes se guardan, donde, con que limite y como se limpia (PS-08). `Image.network` solo tiene cache en memoria: se pierde al cerrar la app.

## Decision

**Implementacion propia** con `LocalImageStore` y la tabla `image_cache` (creada en el esquema v2).

- **Que se guarda:** el artwork que se muestra en una tarjeta del catalogo o en el detalle (normal o shiny), en el momento de mostrarse. No se descargan todas al sincronizar.
- **Donde:** un archivo por imagen en el directorio de soporte de la app (`images/`), que es privado y el sistema no vacia como la cache. El nombre es la URL en base64 (estable y valido en disco). La tabla guarda URL, nombre del archivo, tamano, fecha de creacion y ultimo uso.
- **Limite y limpieza:** 150 MB. Tras guardar una imagen, si el total pasa el limite se borran las de uso mas antiguo (LRU, indice `image_cache_lru`), fila y archivo. Cada lectura actualiza el ultimo uso.
- **Lectura:** `PokemonImage` pide la ruta local por `localImagePathProvider`. Si existe, `Image.file`; si no, se descarga (30 s de timeout, solo respuestas `image/*` de hasta 5 MB) y se guarda; si no se pudo, intenta la red sin guardar y al final muestra el respaldo "Sin imagen".
- **Seguridad de datos:** el archivo se escribe como `.part` y se renombra, y la fila se inserta despues; nunca queda una fila apuntando a un archivo a medias. Si el archivo desaparece, se borra la fila y se vuelve a bajar. Varias tarjetas con la misma URL comparten una sola descarga.

## Alternativas

- `cached_network_image`: resuelve lo mismo, pero agrega varias dependencias (incluida `sqflite`, una segunda base SQLite) y su limpieza es por antiguedad y numero de archivos, no por espacio en disco, asi que no cumple PS-08 tal cual sin configurarlo. Tampoco usaria la tabla `image_cache` del esquema.
- Guardar las imagenes como BLOB en SQLite: agranda la base y vuelve lentas las consultas y las copias; los archivos son lo usual para binarios grandes.
- Descargar todos los artworks al sincronizar: son ~1300 imagenes (cientos de MB) y pasaria el limite; se guardan solo las que el usuario ve.

## Consecuencias

PA-10 se cumple para todo Pokemon visto al menos una vez con conexion. La trivia (Fase 6) puede usar como umbral los Pokemon con imagen local. *(Seguimiento: la trivia exige 20 Pokemon con imagen guardada.)* Un Pokemon nunca visto online se muestra offline con el respaldo. Agregar `path_provider` (ya transitiva por `drift_flutter`) es la unica dependencia nueva.

Implementacion: [almacen](<../lib/core/images/local_image_store.dart>), [descarga](<../lib/core/network/image_downloader.dart>), [providers](<../lib/app/image_dependencies.dart>) y [widget](<../lib/features/pokemon/presentation/pokemon_image.dart>). Pruebas en `test/local_image_store_test.dart`, `test/image_downloader_test.dart` y `test/pokemon_card_test.dart`.
