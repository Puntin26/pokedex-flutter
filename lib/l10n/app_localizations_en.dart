// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pokédex';

  @override
  String get navCatalog => 'Pokémon';

  @override
  String get navFavorites => 'Favorites';

  @override
  String get navTrivia => 'Trivia';

  @override
  String get languageMenu => 'Language';

  @override
  String get languageSystem => 'System language';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get statusChecking => 'Checking connection...';

  @override
  String get statusOnline => 'Online';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusServiceUnavailable => 'Service unavailable';

  @override
  String get activitySyncing => 'Syncing';

  @override
  String get activityRetrying => 'Retrying';

  @override
  String get noStoredData => 'No saved data';

  @override
  String get dataRemote => 'Remote data';

  @override
  String get dataLocal => 'Local data';

  @override
  String updatedAt(String time) {
    return 'updated $time';
  }

  @override
  String get staleData => 'outdated';

  @override
  String get outageSimulation => 'Simulation: API down';

  @override
  String get retry => 'Retry';

  @override
  String get catalogUpdating => 'Updating catalog...';

  @override
  String get catalogLoading => 'Loading catalog...';

  @override
  String get catalogEmpty => 'No Pokémon saved yet.';

  @override
  String get catalogNoResults => 'No Pokémon match the search or filters.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String catalogPartial(int downloaded, int total) {
    return 'Partial catalog: $downloaded of $total Pokémon downloaded. Search may not show all of them.';
  }

  @override
  String get catalogReadError => 'Could not read the local catalog.';

  @override
  String get catalogSyncError => 'Could not update the catalog.';

  @override
  String get searchByName => 'Search by name';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get filterType => 'Type';

  @override
  String get allTypes => 'All types';

  @override
  String get filterGeneration => 'Generation';

  @override
  String get allGenerations => 'All generations';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortNumber => 'Number';

  @override
  String get sortName => 'Name';

  @override
  String get sortBaseTotal => 'Base total';

  @override
  String get sortDescending => 'Descending order';

  @override
  String get sortAscending => 'Ascending order';

  @override
  String get filterAbility => 'Ability';

  @override
  String abilityChip(String name) {
    return 'Ability: $name';
  }

  @override
  String get abilitySelected => 'selected';

  @override
  String get removeAbilityFilter => 'Remove ability filter';

  @override
  String get missingImage => 'No image';

  @override
  String get loadingImage => 'Loading image';

  @override
  String imageOf(String name) {
    return 'Image of $name';
  }

  @override
  String shinyImageOf(String name) {
    return 'Shiny image of $name';
  }

  @override
  String get favoritesReadError => 'Could not read favorites.';

  @override
  String get favoritesLoading => 'Loading favorites...';

  @override
  String favoriteRemoved(String name) {
    return '$name removed from favorites';
  }

  @override
  String get undo => 'Undo';

  @override
  String get favoritesEmpty => 'You have no favorites yet.';

  @override
  String get favoritesEmptyHint =>
      'Tap the heart on a Pokémon in the catalog to save it here.';

  @override
  String get goToCatalog => 'Go to catalog';

  @override
  String removeFavorite(String name) {
    return 'Remove $name from favorites';
  }

  @override
  String addFavorite(String name) {
    return 'Add $name to favorites';
  }

  @override
  String get pokemonFallbackTitle => 'Pokémon';

  @override
  String get share => 'Share';

  @override
  String get detailReadError => 'Could not read the saved details.';

  @override
  String get detailDownloading => 'Downloading full details...';

  @override
  String get detailUpdateFailed => 'Could not update; showing saved data.';

  @override
  String detailMissingFull(String reason) {
    return 'Full details unavailable: $reason Showing catalog data.';
  }

  @override
  String get detailDownloadingPokemon => 'Downloading Pokémon data...';

  @override
  String detailNotStored(String reason) {
    return 'This Pokémon is not saved yet. $reason';
  }

  @override
  String get connectToDownload => 'Connect to the Internet to download it.';

  @override
  String get shiny => 'Shiny';

  @override
  String get showNormal => 'Show normal version';

  @override
  String get showShiny => 'Show shiny version';

  @override
  String get forms => 'Forms';

  @override
  String get baseStats => 'Base stats';

  @override
  String get shownAfterDetail => 'Shown once the details are downloaded.';

  @override
  String statSemantics(String stat, int value, int percent) {
    return '$stat: $value, $percent percent';
  }

  @override
  String statTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get abilities => 'Abilities';

  @override
  String get noAbilities => 'No abilities recorded.';

  @override
  String get hiddenAbility => 'Hidden';

  @override
  String get matchups => 'Weaknesses and resistances';

  @override
  String get shownAfterTypeChart => 'Shown once the type chart is downloaded.';

  @override
  String get evolutions => 'Evolutions';

  @override
  String get noEvolution => 'Does not evolve';

  @override
  String get notStored => 'Not saved';

  @override
  String get openDetail => 'Open details';

  @override
  String get facts => 'Facts';

  @override
  String get height => 'Height';

  @override
  String get weight => 'Weight';

  @override
  String get eggGroups => 'Egg groups';

  @override
  String get none => 'None';

  @override
  String get games => 'Games';

  @override
  String get moves => 'Moves';

  @override
  String get allMethods => 'All';

  @override
  String get moveSortLevel => 'Sort: level';

  @override
  String get moveSortName => 'Sort: name';

  @override
  String get noMoves => 'No moves for this filter.';

  @override
  String moveLevel(int level) {
    return 'Level $level';
  }

  @override
  String movePower(int power) {
    return 'Power $power';
  }

  @override
  String moveAccuracy(int accuracy) {
    return 'Accuracy $accuracy';
  }

  @override
  String get statHp => 'HP';

  @override
  String get statAttack => 'Attack';

  @override
  String get statDefense => 'Defense';

  @override
  String get statSpecialAttack => 'Sp. Atk';

  @override
  String get statSpecialDefense => 'Sp. Def';

  @override
  String get statSpeed => 'Speed';

  @override
  String get methodLevelUp => 'Level';

  @override
  String get methodMachine => 'TM';

  @override
  String get methodTutor => 'Tutor';

  @override
  String get methodEgg => 'Egg';

  @override
  String evolutionLevel(int level) {
    return 'Level $level';
  }

  @override
  String evolutionFriendship(int value) {
    return 'Friendship $value';
  }

  @override
  String get evolutionLevelUp => 'Level up';

  @override
  String evolutionUseItem(String item) {
    return 'Use $item';
  }

  @override
  String get evolutionItem => 'item';

  @override
  String get evolutionTrade => 'Trade';

  @override
  String evolutionTradeWith(String item) {
    return 'Trade holding $item';
  }

  @override
  String get evolutionDay => 'during the day';

  @override
  String get evolutionNight => 'at night';

  @override
  String shareTypes(String types) {
    return 'Type: $types';
  }

  @override
  String shareBaseTotal(int total) {
    return 'Base total: $total';
  }

  @override
  String get shareSource => 'Data from PokeAPI (pokeapi.co)';

  @override
  String get failureTimeout => 'PokeAPI took too long to respond.';

  @override
  String get failureNetwork => 'No Internet connection.';

  @override
  String get failureServiceUnavailable => 'PokeAPI is unavailable right now.';

  @override
  String get failureRateLimited =>
      'Too many requests to PokeAPI; try again later.';

  @override
  String get failureInvalidResponse =>
      'PokeAPI returned data that could not be read.';

  @override
  String get failureStorage => 'Could not read or save local data.';

  @override
  String get failureUnknown => 'Could not download.';

  @override
  String get triviaTitle => 'Trivia';

  @override
  String typeName(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'normal': 'Normal',
      'fighting': 'Fighting',
      'flying': 'Flying',
      'poison': 'Poison',
      'ground': 'Ground',
      'rock': 'Rock',
      'bug': 'Bug',
      'ghost': 'Ghost',
      'steel': 'Steel',
      'fire': 'Fire',
      'water': 'Water',
      'grass': 'Grass',
      'electric': 'Electric',
      'psychic': 'Psychic',
      'ice': 'Ice',
      'dragon': 'Dragon',
      'dark': 'Dark',
      'fairy': 'Fairy',
      'stellar': 'Stellar',
      'unknown': 'Unknown',
      'shadow': 'Shadow',
      'other': '$type',
    });
    return '$_temp0';
  }

  @override
  String get triviaIntro =>
      'Guess the Pokémon from its silhouette. You have 15 seconds per question.';

  @override
  String get triviaPlay => 'Play';

  @override
  String triviaNotEnough(int required, int available) {
    return 'To play offline you need $required Pokémon with a saved image and you have $available. They are saved when you view them in the catalog.';
  }

  @override
  String get triviaLoadError => 'Could not read the saved Pokémon.';

  @override
  String triviaQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String triviaScore(int points) {
    return 'Points: $points';
  }

  @override
  String triviaSecondsLeft(int seconds) {
    return '$seconds s';
  }

  @override
  String triviaSecondsLeftSemantics(int seconds) {
    return '$seconds seconds left';
  }

  @override
  String get triviaSilhouette => 'Silhouette of a mystery Pokémon';

  @override
  String triviaCorrect(int points) {
    return 'Correct! +$points points';
  }

  @override
  String triviaWrong(String name) {
    return 'Wrong. It was $name.';
  }

  @override
  String triviaTimeUp(String name) {
    return 'Time\'s up. It was $name.';
  }

  @override
  String get triviaCorrectOption => 'Correct answer';

  @override
  String get triviaWrongOption => 'Your answer';

  @override
  String get triviaNext => 'Next';

  @override
  String get triviaSeeResult => 'See result';

  @override
  String get triviaFinished => 'Game over!';

  @override
  String triviaFinalScore(int points) {
    return '$points points';
  }

  @override
  String triviaCorrectCount(int correct, int total) {
    return 'Correct: $correct of $total';
  }

  @override
  String get triviaPlayAgain => 'Play again';

  @override
  String get triviaRanking => 'Local ranking';

  @override
  String get triviaRankingEmpty => 'No saved games yet.';

  @override
  String get triviaRankingError => 'Could not read the ranking.';

  @override
  String get triviaSaveError => 'Could not save the result to the ranking.';

  @override
  String get triviaNewResult => 'New';

  @override
  String achievementsTitle(int unlocked, int total) {
    return 'Achievements ($unlocked of $total)';
  }

  @override
  String get achievementUnlockedBanner => 'Achievement unlocked!';

  @override
  String get achievementLocked => 'Locked';

  @override
  String achievementUnlockedOn(String date) {
    return 'Unlocked on $date';
  }

  @override
  String get achievementFirstGame => 'First game';

  @override
  String get achievementFirstGameHint => 'Finish your first game.';

  @override
  String get achievementTenGames => 'Dedicated trainer';

  @override
  String achievementTenGamesHint(int count) {
    return 'Finish $count games.';
  }

  @override
  String get achievementFiftyGames => 'Trivia master';

  @override
  String achievementFiftyGamesHint(int count) {
    return 'Finish $count games.';
  }

  @override
  String get achievementScore100 => 'A hundred points';

  @override
  String achievementScore100Hint(int points) {
    return 'Score $points points or more in one game.';
  }

  @override
  String get achievementPerfectGame => 'Perfect game';

  @override
  String achievementPerfectGameHint(int count) {
    return 'Answer $count questions in a row correctly.';
  }

  @override
  String get pokemonCardTitle => 'Pokémon Card';

  @override
  String get pokemonCardOpen => 'Create Pokémon Card';

  @override
  String get pokemonCardShare => 'Share image';

  @override
  String get pokemonCardError => 'Could not create the image.';

  @override
  String pokemonCardSemantics(String name, String types, String details) {
    return 'Pokémon Card of $name: $types. $details';
  }

  @override
  String get pokemonCardFooter => 'Pokédex · data from PokeAPI';

  @override
  String get themeMenu => 'Theme';

  @override
  String get themeSystem => 'System theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get detailTabDetails => 'Details';

  @override
  String get detailTabStats => 'Stats';

  @override
  String get category => 'Category';

  @override
  String get noDescription => 'No description.';

  @override
  String currentPokemon(String name) {
    return '$name, current Pokémon';
  }

  @override
  String get statShortHp => 'HP';

  @override
  String get statShortAttack => 'ATK';

  @override
  String get statShortDefense => 'DEF';

  @override
  String get statShortSpecialAttack => 'S.ATK';

  @override
  String get statShortSpecialDefense => 'S.DEF';

  @override
  String get statShortSpeed => 'SPD';

  @override
  String get catalogSubtitle =>
      'Search for Pokémon by name and use the filters to narrow the list.';

  @override
  String get catalogSearchHint => 'What Pokémon are you looking for?';

  @override
  String get filters => 'Filters';

  @override
  String filterActive(String filter) {
    return '$filter (active)';
  }

  @override
  String get drawerSubtitle => 'Your Pokémon guide, even offline';

  @override
  String get drawerCatalogHint => 'Explore, search and filter';

  @override
  String get drawerFavoritesHint => 'Your saved Pokémon';

  @override
  String get drawerTriviaHint => 'Who\'s that Pokémon?';

  @override
  String get drawerFooter => 'Data from PokeAPI · stored on your phone';

  @override
  String get triviaHeadline => 'Who\'s that Pokémon?';

  @override
  String triviaRuleQuestions(int count) {
    return '$count questions';
  }

  @override
  String triviaRuleTime(int seconds) {
    return '$seconds s per question';
  }

  @override
  String get triviaRuleBonus => 'Speed bonus';

  @override
  String triviaStreak(int count) {
    return '$count streak';
  }

  @override
  String triviaBestStreak(int count) {
    return 'Best streak: $count';
  }

  @override
  String triviaStars(int stars) {
    return '$stars of 3 stars';
  }

  @override
  String triviaReveal(String name) {
    return 'It\'s $name!';
  }

  @override
  String get sortFavoritedAt => 'Recently added';

  @override
  String get favoritesSearchHint => 'Search your favorites';

  @override
  String get favoritesNoResults => 'No favorite matches the search or filters.';

  @override
  String get connectionDetailsTitle => 'Connection status';

  @override
  String get connectionDetailsHint => 'Show connection details';
}
