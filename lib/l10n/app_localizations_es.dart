// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get navCatalog => 'Pokémon';

  @override
  String get navFavorites => 'Favoritos';

  @override
  String get navTrivia => 'Trivia';

  @override
  String get languageMenu => 'Idioma';

  @override
  String get languageSystem => 'Idioma del sistema';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get statusChecking => 'Comprobando conexión...';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusServiceUnavailable => 'Servicio no disponible';

  @override
  String get activitySyncing => 'Sincronizando';

  @override
  String get activityRetrying => 'Reintentando';

  @override
  String get noStoredData => 'Sin datos guardados';

  @override
  String get dataRemote => 'Datos remotos';

  @override
  String get dataLocal => 'Datos locales';

  @override
  String updatedAt(String time) {
    return 'actualizado $time';
  }

  @override
  String get staleData => 'desactualizado';

  @override
  String get outageSimulation => 'Simulación: API caída';

  @override
  String get retry => 'Reintentar';

  @override
  String get catalogUpdating => 'Actualizando catálogo...';

  @override
  String get catalogLoading => 'Cargando catálogo...';

  @override
  String get catalogEmpty => 'No hay Pokémon guardados.';

  @override
  String get catalogNoResults =>
      'Ningún Pokémon coincide con la búsqueda o los filtros.';

  @override
  String get clearFilters => 'Limpiar filtros';

  @override
  String catalogPartial(int downloaded, int total) {
    return 'Catálogo parcial: $downloaded de $total Pokémon descargados. La búsqueda puede no mostrar todos.';
  }

  @override
  String get catalogReadError => 'No se pudo leer el catálogo local.';

  @override
  String get catalogSyncError => 'No se pudo actualizar el catálogo.';

  @override
  String get searchByName => 'Buscar por nombre';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get filterType => 'Tipo';

  @override
  String get allTypes => 'Todos los tipos';

  @override
  String get filterGeneration => 'Generación';

  @override
  String get allGenerations => 'Todas las generaciones';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortNumber => 'Número';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortBaseTotal => 'Total base';

  @override
  String get sortDescending => 'Orden descendente';

  @override
  String get sortAscending => 'Orden ascendente';

  @override
  String get filterAbility => 'Habilidad';

  @override
  String abilityChip(String name) {
    return 'Habilidad: $name';
  }

  @override
  String get abilitySelected => 'seleccionada';

  @override
  String get removeAbilityFilter => 'Quitar filtro de habilidad';

  @override
  String get missingImage => 'Sin imagen';

  @override
  String get loadingImage => 'Cargando imagen';

  @override
  String imageOf(String name) {
    return 'Imagen de $name';
  }

  @override
  String shinyImageOf(String name) {
    return 'Imagen shiny de $name';
  }

  @override
  String get favoritesReadError => 'No se pudieron leer los favoritos.';

  @override
  String get favoritesLoading => 'Cargando favoritos...';

  @override
  String favoriteRemoved(String name) {
    return '$name quitado de favoritos';
  }

  @override
  String get undo => 'Deshacer';

  @override
  String get favoritesEmpty => 'Aún no tienes favoritos.';

  @override
  String get favoritesEmptyHint =>
      'Toca el corazón de un Pokémon en el catálogo para guardarlo aquí.';

  @override
  String get goToCatalog => 'Ir al catálogo';

  @override
  String removeFavorite(String name) {
    return 'Quitar $name de favoritos';
  }

  @override
  String addFavorite(String name) {
    return 'Agregar $name a favoritos';
  }

  @override
  String get pokemonFallbackTitle => 'Pokémon';

  @override
  String get share => 'Compartir';

  @override
  String get detailReadError => 'No se pudo leer el detalle guardado.';

  @override
  String get detailDownloading => 'Descargando el detalle completo...';

  @override
  String get detailUpdateFailed =>
      'No se pudo actualizar; se muestran los datos guardados.';

  @override
  String detailMissingFull(String reason) {
    return 'Sin el detalle completo: $reason Se muestran los datos del catálogo.';
  }

  @override
  String get detailDownloadingPokemon => 'Descargando datos del Pokémon...';

  @override
  String detailNotStored(String reason) {
    return 'Este Pokémon aún no está guardado. $reason';
  }

  @override
  String get connectToDownload => 'Conéctate a Internet para descargarlo.';

  @override
  String get shiny => 'Shiny';

  @override
  String get showNormal => 'Ver versión normal';

  @override
  String get showShiny => 'Ver versión shiny';

  @override
  String get forms => 'Formas';

  @override
  String get baseStats => 'Estadísticas base';

  @override
  String get shownAfterDetail => 'Se muestran al descargar el detalle.';

  @override
  String statSemantics(String stat, int value, int percent) {
    return '$stat: $value, $percent por ciento';
  }

  @override
  String statTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get abilities => 'Habilidades';

  @override
  String get noAbilities => 'Sin habilidades registradas.';

  @override
  String get hiddenAbility => 'Oculta';

  @override
  String get matchups => 'Debilidades y resistencias';

  @override
  String get shownAfterTypeChart =>
      'Se muestran al descargar la tabla de tipos.';

  @override
  String get evolutions => 'Evoluciones';

  @override
  String get noEvolution => 'No evoluciona';

  @override
  String get notStored => 'No está guardado';

  @override
  String get openDetail => 'Abrir detalle';

  @override
  String get facts => 'Datos';

  @override
  String get height => 'Altura';

  @override
  String get weight => 'Peso';

  @override
  String get eggGroups => 'Grupos huevo';

  @override
  String get none => 'Ninguno';

  @override
  String get games => 'Juegos';

  @override
  String get moves => 'Movimientos';

  @override
  String get allMethods => 'Todos';

  @override
  String get moveSortLevel => 'Orden: nivel';

  @override
  String get moveSortName => 'Orden: nombre';

  @override
  String get noMoves => 'Sin movimientos para este filtro.';

  @override
  String moveLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String movePower(int power) {
    return 'Poder $power';
  }

  @override
  String moveAccuracy(int accuracy) {
    return 'Precisión $accuracy';
  }

  @override
  String get statHp => 'PS';

  @override
  String get statAttack => 'Ataque';

  @override
  String get statDefense => 'Defensa';

  @override
  String get statSpecialAttack => 'At. esp.';

  @override
  String get statSpecialDefense => 'Def. esp.';

  @override
  String get statSpeed => 'Velocidad';

  @override
  String get methodLevelUp => 'Nivel';

  @override
  String get methodMachine => 'MT';

  @override
  String get methodTutor => 'Tutor';

  @override
  String get methodEgg => 'Huevo';

  @override
  String evolutionLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String evolutionFriendship(int value) {
    return 'Amistad $value';
  }

  @override
  String get evolutionLevelUp => 'Subir de nivel';

  @override
  String evolutionUseItem(String item) {
    return 'Usar $item';
  }

  @override
  String get evolutionItem => 'objeto';

  @override
  String get evolutionTrade => 'Intercambio';

  @override
  String evolutionTradeWith(String item) {
    return 'Intercambio con $item';
  }

  @override
  String get evolutionDay => 'de día';

  @override
  String get evolutionNight => 'de noche';

  @override
  String shareTypes(String types) {
    return 'Tipo: $types';
  }

  @override
  String shareBaseTotal(int total) {
    return 'Total base: $total';
  }

  @override
  String get shareSource => 'Datos de PokeAPI (pokeapi.co)';

  @override
  String get failureTimeout => 'PokeAPI tardó demasiado en responder.';

  @override
  String get failureNetwork => 'Sin conexión a Internet.';

  @override
  String get failureServiceUnavailable =>
      'PokeAPI no está disponible por ahora.';

  @override
  String get failureRateLimited =>
      'Demasiadas solicitudes a PokeAPI; inténtalo más tarde.';

  @override
  String get failureInvalidResponse =>
      'PokeAPI respondió datos que no se pudieron leer.';

  @override
  String get failureStorage =>
      'No se pudieron leer o guardar los datos locales.';

  @override
  String get failureUnknown => 'No se pudo descargar.';

  @override
  String get triviaTitle => 'Trivia';

  @override
  String typeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'normal': 'Normal',
      'fighting': 'Lucha',
      'flying': 'Volador',
      'poison': 'Veneno',
      'ground': 'Tierra',
      'rock': 'Roca',
      'bug': 'Bicho',
      'ghost': 'Fantasma',
      'steel': 'Acero',
      'fire': 'Fuego',
      'water': 'Agua',
      'grass': 'Planta',
      'electric': 'Eléctrico',
      'psychic': 'Psíquico',
      'ice': 'Hielo',
      'dragon': 'Dragón',
      'dark': 'Siniestro',
      'fairy': 'Hada',
      'stellar': 'Astral',
      'unknown': 'Desconocido',
      'shadow': 'Oscuro',
      'other': '$type',
    });
    return '$_temp0';
  }

  @override
  String get triviaIntro =>
      'Adivina el Pokémon por su silueta. Tienes 15 segundos por pregunta.';

  @override
  String get triviaPlay => 'Jugar';

  @override
  String triviaNotEnough(int required, int available) {
    return 'Para jugar sin conexión hacen falta $required Pokémon con imagen guardada y hay $available. Se guardan al verlos en el catálogo.';
  }

  @override
  String get triviaLoadError => 'No se pudieron leer los Pokémon guardados.';

  @override
  String triviaQuestionProgress(int current, int total) {
    return 'Pregunta $current de $total';
  }

  @override
  String triviaScore(int points) {
    return 'Puntos: $points';
  }

  @override
  String triviaSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String triviaSecondsLeftSemantics(int seconds) {
    return 'Quedan $seconds segundos';
  }

  @override
  String get triviaSilhouette => 'Silueta de un Pokémon misterioso';

  @override
  String triviaCorrect(int points) {
    return '¡Correcto! +$points puntos';
  }

  @override
  String triviaWrong(String name) {
    return 'Incorrecto. Era $name.';
  }

  @override
  String triviaTimeUp(String name) {
    return 'Se acabó el tiempo. Era $name.';
  }

  @override
  String get triviaCorrectOption => 'Respuesta correcta';

  @override
  String get triviaWrongOption => 'Tu respuesta';

  @override
  String get triviaNext => 'Siguiente';

  @override
  String get triviaSeeResult => 'Ver resultado';

  @override
  String get triviaFinished => '¡Partida terminada!';

  @override
  String triviaFinalScore(int points) {
    return '$points puntos';
  }

  @override
  String triviaCorrectCount(int correct, int total) {
    return 'Aciertos: $correct de $total';
  }

  @override
  String get triviaPlayAgain => 'Jugar otra vez';

  @override
  String get triviaRanking => 'Ranking local';

  @override
  String get triviaRankingEmpty => 'Aún no hay partidas guardadas.';

  @override
  String get triviaRankingError => 'No se pudo leer el ranking.';

  @override
  String get triviaSaveError =>
      'No se pudo guardar el resultado en el ranking.';

  @override
  String get triviaNewResult => 'Nueva';

  @override
  String achievementsTitle(int unlocked, int total) {
    return 'Logros ($unlocked de $total)';
  }

  @override
  String get achievementUnlockedBanner => '¡Logro desbloqueado!';

  @override
  String get achievementLocked => 'Bloqueado';

  @override
  String achievementUnlockedOn(String date) {
    return 'Desbloqueado el $date';
  }

  @override
  String get achievementFirstGame => 'Primera partida';

  @override
  String get achievementFirstGameHint => 'Termina tu primera partida.';

  @override
  String get achievementTenGames => 'Entrenador constante';

  @override
  String achievementTenGamesHint(int count) {
    return 'Termina $count partidas.';
  }

  @override
  String get achievementFiftyGames => 'Maestro de la trivia';

  @override
  String achievementFiftyGamesHint(int count) {
    return 'Termina $count partidas.';
  }

  @override
  String get achievementScore100 => 'Cien puntos';

  @override
  String achievementScore100Hint(int points) {
    return 'Consigue $points puntos o más en una partida.';
  }

  @override
  String get achievementPerfectGame => 'Partida perfecta';

  @override
  String achievementPerfectGameHint(int count) {
    return 'Acierta $count preguntas seguidas.';
  }

  @override
  String get pokemonCardTitle => 'Pokémon Card';

  @override
  String get pokemonCardOpen => 'Crear Pokémon Card';

  @override
  String get pokemonCardShare => 'Compartir imagen';

  @override
  String get pokemonCardError => 'No se pudo crear la imagen.';

  @override
  String pokemonCardSemantics(String name, String types, String details) {
    return 'Pokémon Card de $name: $types. $details';
  }

  @override
  String get pokemonCardFooter => 'Pokédex · datos de PokeAPI';

  @override
  String get themeMenu => 'Tema';

  @override
  String get themeSystem => 'Tema del sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get detailTabDetails => 'Detalles';

  @override
  String get detailTabStats => 'Estadísticas';

  @override
  String get category => 'Categoría';

  @override
  String get noDescription => 'Sin descripción.';

  @override
  String currentPokemon(String name) {
    return '$name, Pokémon actual';
  }

  @override
  String get statShortHp => 'PS';

  @override
  String get statShortAttack => 'ATQ';

  @override
  String get statShortDefense => 'DEF';

  @override
  String get statShortSpecialAttack => 'AT.E';

  @override
  String get statShortSpecialDefense => 'DEF.E';

  @override
  String get statShortSpeed => 'VEL';

  @override
  String get catalogSubtitle =>
      'Busca Pokémon por nombre y usa los filtros para afinar la lista.';

  @override
  String get catalogSearchHint => '¿Qué Pokémon buscas?';

  @override
  String get filters => 'Filtros';

  @override
  String filterActive(String filter) {
    return '$filter (activo)';
  }

  @override
  String get drawerSubtitle => 'Tu guía Pokémon, también sin conexión';

  @override
  String get drawerCatalogHint => 'Explora, busca y filtra';

  @override
  String get drawerFavoritesHint => 'Tus Pokémon guardados';

  @override
  String get drawerTriviaHint => '¿Quién es ese Pokémon?';

  @override
  String get drawerFooter => 'Datos de PokeAPI · se guardan en tu teléfono';

  @override
  String get triviaHeadline => '¿Quién es ese Pokémon?';

  @override
  String triviaRuleQuestions(int count) {
    return '$count preguntas';
  }

  @override
  String triviaRuleTime(int seconds) {
    return '$seconds s por pregunta';
  }

  @override
  String get triviaRuleBonus => 'Bonus por rapidez';

  @override
  String triviaStreak(int count) {
    return 'Racha de $count';
  }

  @override
  String triviaBestStreak(int count) {
    return 'Mejor racha: $count';
  }

  @override
  String triviaStars(int stars) {
    return '$stars de 3 estrellas';
  }

  @override
  String triviaReveal(String name) {
    return '¡Es $name!';
  }

  @override
  String get sortFavoritedAt => 'Agregados recientemente';

  @override
  String get favoritesSearchHint => 'Busca entre tus favoritos';

  @override
  String get favoritesNoResults =>
      'Ningún favorito coincide con la búsqueda o los filtros.';

  @override
  String get connectionDetailsTitle => 'Estado de la conexión';

  @override
  String get connectionDetailsHint => 'Ver detalles de la conexión';
}
