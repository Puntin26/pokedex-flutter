import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokédex'**
  String get appTitle;

  /// No description provided for @navCatalog.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get navCatalog;

  /// No description provided for @navFavorites.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get navFavorites;

  /// No description provided for @navTrivia.
  ///
  /// In es, this message translates to:
  /// **'Trivia'**
  String get navTrivia;

  /// No description provided for @languageMenu.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageMenu;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Idioma del sistema'**
  String get languageSystem;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @statusChecking.
  ///
  /// In es, this message translates to:
  /// **'Comprobando conexión...'**
  String get statusChecking;

  /// No description provided for @statusOnline.
  ///
  /// In es, this message translates to:
  /// **'Online'**
  String get statusOnline;

  /// No description provided for @statusOffline.
  ///
  /// In es, this message translates to:
  /// **'Offline'**
  String get statusOffline;

  /// No description provided for @statusServiceUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Servicio no disponible'**
  String get statusServiceUnavailable;

  /// No description provided for @activitySyncing.
  ///
  /// In es, this message translates to:
  /// **'Sincronizando'**
  String get activitySyncing;

  /// No description provided for @activityRetrying.
  ///
  /// In es, this message translates to:
  /// **'Reintentando'**
  String get activityRetrying;

  /// No description provided for @noStoredData.
  ///
  /// In es, this message translates to:
  /// **'Sin datos guardados'**
  String get noStoredData;

  /// No description provided for @dataRemote.
  ///
  /// In es, this message translates to:
  /// **'Datos remotos'**
  String get dataRemote;

  /// No description provided for @dataLocal.
  ///
  /// In es, this message translates to:
  /// **'Datos locales'**
  String get dataLocal;

  /// No description provided for @updatedAt.
  ///
  /// In es, this message translates to:
  /// **'actualizado {time}'**
  String updatedAt(String time);

  /// No description provided for @staleData.
  ///
  /// In es, this message translates to:
  /// **'desactualizado'**
  String get staleData;

  /// No description provided for @outageSimulation.
  ///
  /// In es, this message translates to:
  /// **'Simulación: API caída'**
  String get outageSimulation;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @catalogUpdating.
  ///
  /// In es, this message translates to:
  /// **'Actualizando catálogo...'**
  String get catalogUpdating;

  /// No description provided for @catalogLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando catálogo...'**
  String get catalogLoading;

  /// No description provided for @catalogEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay Pokémon guardados.'**
  String get catalogEmpty;

  /// No description provided for @catalogNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún Pokémon coincide con la búsqueda o los filtros.'**
  String get catalogNoResults;

  /// No description provided for @clearFilters.
  ///
  /// In es, this message translates to:
  /// **'Limpiar filtros'**
  String get clearFilters;

  /// No description provided for @catalogPartial.
  ///
  /// In es, this message translates to:
  /// **'Catálogo parcial: {downloaded} de {total} Pokémon descargados. La búsqueda puede no mostrar todos.'**
  String catalogPartial(int downloaded, int total);

  /// No description provided for @catalogReadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el catálogo local.'**
  String get catalogReadError;

  /// No description provided for @catalogSyncError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el catálogo.'**
  String get catalogSyncError;

  /// No description provided for @searchByName.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre'**
  String get searchByName;

  /// No description provided for @clearSearch.
  ///
  /// In es, this message translates to:
  /// **'Borrar búsqueda'**
  String get clearSearch;

  /// No description provided for @filterType.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get filterType;

  /// No description provided for @allTypes.
  ///
  /// In es, this message translates to:
  /// **'Todos los tipos'**
  String get allTypes;

  /// No description provided for @filterGeneration.
  ///
  /// In es, this message translates to:
  /// **'Generación'**
  String get filterGeneration;

  /// No description provided for @allGenerations.
  ///
  /// In es, this message translates to:
  /// **'Todas las generaciones'**
  String get allGenerations;

  /// No description provided for @sortBy.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por'**
  String get sortBy;

  /// No description provided for @sortNumber.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get sortNumber;

  /// No description provided for @sortName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get sortName;

  /// No description provided for @sortBaseTotal.
  ///
  /// In es, this message translates to:
  /// **'Total base'**
  String get sortBaseTotal;

  /// No description provided for @sortDescending.
  ///
  /// In es, this message translates to:
  /// **'Orden descendente'**
  String get sortDescending;

  /// No description provided for @sortAscending.
  ///
  /// In es, this message translates to:
  /// **'Orden ascendente'**
  String get sortAscending;

  /// No description provided for @filterAbility.
  ///
  /// In es, this message translates to:
  /// **'Habilidad'**
  String get filterAbility;

  /// No description provided for @abilityChip.
  ///
  /// In es, this message translates to:
  /// **'Habilidad: {name}'**
  String abilityChip(String name);

  /// No description provided for @abilitySelected.
  ///
  /// In es, this message translates to:
  /// **'seleccionada'**
  String get abilitySelected;

  /// No description provided for @removeAbilityFilter.
  ///
  /// In es, this message translates to:
  /// **'Quitar filtro de habilidad'**
  String get removeAbilityFilter;

  /// No description provided for @missingImage.
  ///
  /// In es, this message translates to:
  /// **'Sin imagen'**
  String get missingImage;

  /// No description provided for @loadingImage.
  ///
  /// In es, this message translates to:
  /// **'Cargando imagen'**
  String get loadingImage;

  /// No description provided for @imageOf.
  ///
  /// In es, this message translates to:
  /// **'Imagen de {name}'**
  String imageOf(String name);

  /// No description provided for @shinyImageOf.
  ///
  /// In es, this message translates to:
  /// **'Imagen shiny de {name}'**
  String shinyImageOf(String name);

  /// No description provided for @favoritesReadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron leer los favoritos.'**
  String get favoritesReadError;

  /// No description provided for @favoritesLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando favoritos...'**
  String get favoritesLoading;

  /// No description provided for @favoriteRemoved.
  ///
  /// In es, this message translates to:
  /// **'{name} quitado de favoritos'**
  String favoriteRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undo;

  /// No description provided for @favoritesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes favoritos.'**
  String get favoritesEmpty;

  /// No description provided for @favoritesEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'Toca el corazón de un Pokémon en el catálogo para guardarlo aquí.'**
  String get favoritesEmptyHint;

  /// No description provided for @goToCatalog.
  ///
  /// In es, this message translates to:
  /// **'Ir al catálogo'**
  String get goToCatalog;

  /// No description provided for @removeFavorite.
  ///
  /// In es, this message translates to:
  /// **'Quitar {name} de favoritos'**
  String removeFavorite(String name);

  /// No description provided for @addFavorite.
  ///
  /// In es, this message translates to:
  /// **'Agregar {name} a favoritos'**
  String addFavorite(String name);

  /// No description provided for @pokemonFallbackTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get pokemonFallbackTitle;

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @detailReadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el detalle guardado.'**
  String get detailReadError;

  /// No description provided for @detailDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando el detalle completo...'**
  String get detailDownloading;

  /// No description provided for @detailUpdateFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar; se muestran los datos guardados.'**
  String get detailUpdateFailed;

  /// No description provided for @detailMissingFull.
  ///
  /// In es, this message translates to:
  /// **'Sin el detalle completo: {reason} Se muestran los datos del catálogo.'**
  String detailMissingFull(String reason);

  /// No description provided for @detailDownloadingPokemon.
  ///
  /// In es, this message translates to:
  /// **'Descargando datos del Pokémon...'**
  String get detailDownloadingPokemon;

  /// No description provided for @detailNotStored.
  ///
  /// In es, this message translates to:
  /// **'Este Pokémon aún no está guardado. {reason}'**
  String detailNotStored(String reason);

  /// No description provided for @connectToDownload.
  ///
  /// In es, this message translates to:
  /// **'Conéctate a Internet para descargarlo.'**
  String get connectToDownload;

  /// No description provided for @shiny.
  ///
  /// In es, this message translates to:
  /// **'Shiny'**
  String get shiny;

  /// No description provided for @showNormal.
  ///
  /// In es, this message translates to:
  /// **'Ver versión normal'**
  String get showNormal;

  /// No description provided for @showShiny.
  ///
  /// In es, this message translates to:
  /// **'Ver versión shiny'**
  String get showShiny;

  /// No description provided for @forms.
  ///
  /// In es, this message translates to:
  /// **'Formas'**
  String get forms;

  /// No description provided for @baseStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas base'**
  String get baseStats;

  /// No description provided for @shownAfterDetail.
  ///
  /// In es, this message translates to:
  /// **'Se muestran al descargar el detalle.'**
  String get shownAfterDetail;

  /// No description provided for @statSemantics.
  ///
  /// In es, this message translates to:
  /// **'{stat}: {value}, {percent} por ciento'**
  String statSemantics(String stat, int value, int percent);

  /// No description provided for @statTotal.
  ///
  /// In es, this message translates to:
  /// **'Total: {total}'**
  String statTotal(int total);

  /// No description provided for @abilities.
  ///
  /// In es, this message translates to:
  /// **'Habilidades'**
  String get abilities;

  /// No description provided for @noAbilities.
  ///
  /// In es, this message translates to:
  /// **'Sin habilidades registradas.'**
  String get noAbilities;

  /// No description provided for @hiddenAbility.
  ///
  /// In es, this message translates to:
  /// **'Oculta'**
  String get hiddenAbility;

  /// No description provided for @matchups.
  ///
  /// In es, this message translates to:
  /// **'Debilidades y resistencias'**
  String get matchups;

  /// No description provided for @shownAfterTypeChart.
  ///
  /// In es, this message translates to:
  /// **'Se muestran al descargar la tabla de tipos.'**
  String get shownAfterTypeChart;

  /// No description provided for @evolutions.
  ///
  /// In es, this message translates to:
  /// **'Evoluciones'**
  String get evolutions;

  /// No description provided for @noEvolution.
  ///
  /// In es, this message translates to:
  /// **'No evoluciona'**
  String get noEvolution;

  /// No description provided for @notStored.
  ///
  /// In es, this message translates to:
  /// **'No está guardado'**
  String get notStored;

  /// No description provided for @openDetail.
  ///
  /// In es, this message translates to:
  /// **'Abrir detalle'**
  String get openDetail;

  /// No description provided for @facts.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get facts;

  /// No description provided for @height.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get weight;

  /// No description provided for @eggGroups.
  ///
  /// In es, this message translates to:
  /// **'Grupos huevo'**
  String get eggGroups;

  /// No description provided for @none.
  ///
  /// In es, this message translates to:
  /// **'Ninguno'**
  String get none;

  /// No description provided for @games.
  ///
  /// In es, this message translates to:
  /// **'Juegos'**
  String get games;

  /// No description provided for @moves.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get moves;

  /// No description provided for @allMethods.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get allMethods;

  /// No description provided for @moveSortLevel.
  ///
  /// In es, this message translates to:
  /// **'Orden: nivel'**
  String get moveSortLevel;

  /// No description provided for @moveSortName.
  ///
  /// In es, this message translates to:
  /// **'Orden: nombre'**
  String get moveSortName;

  /// No description provided for @noMoves.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos para este filtro.'**
  String get noMoves;

  /// No description provided for @moveLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}'**
  String moveLevel(int level);

  /// No description provided for @movePower.
  ///
  /// In es, this message translates to:
  /// **'Poder {power}'**
  String movePower(int power);

  /// No description provided for @moveAccuracy.
  ///
  /// In es, this message translates to:
  /// **'Precisión {accuracy}'**
  String moveAccuracy(int accuracy);

  /// No description provided for @statHp.
  ///
  /// In es, this message translates to:
  /// **'PS'**
  String get statHp;

  /// No description provided for @statAttack.
  ///
  /// In es, this message translates to:
  /// **'Ataque'**
  String get statAttack;

  /// No description provided for @statDefense.
  ///
  /// In es, this message translates to:
  /// **'Defensa'**
  String get statDefense;

  /// No description provided for @statSpecialAttack.
  ///
  /// In es, this message translates to:
  /// **'At. esp.'**
  String get statSpecialAttack;

  /// No description provided for @statSpecialDefense.
  ///
  /// In es, this message translates to:
  /// **'Def. esp.'**
  String get statSpecialDefense;

  /// No description provided for @statSpeed.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get statSpeed;

  /// No description provided for @methodLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get methodLevelUp;

  /// No description provided for @methodMachine.
  ///
  /// In es, this message translates to:
  /// **'MT'**
  String get methodMachine;

  /// No description provided for @methodTutor.
  ///
  /// In es, this message translates to:
  /// **'Tutor'**
  String get methodTutor;

  /// No description provided for @methodEgg.
  ///
  /// In es, this message translates to:
  /// **'Huevo'**
  String get methodEgg;

  /// No description provided for @evolutionLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}'**
  String evolutionLevel(int level);

  /// No description provided for @evolutionFriendship.
  ///
  /// In es, this message translates to:
  /// **'Amistad {value}'**
  String evolutionFriendship(int value);

  /// No description provided for @evolutionLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Subir de nivel'**
  String get evolutionLevelUp;

  /// No description provided for @evolutionUseItem.
  ///
  /// In es, this message translates to:
  /// **'Usar {item}'**
  String evolutionUseItem(String item);

  /// No description provided for @evolutionItem.
  ///
  /// In es, this message translates to:
  /// **'objeto'**
  String get evolutionItem;

  /// No description provided for @evolutionTrade.
  ///
  /// In es, this message translates to:
  /// **'Intercambio'**
  String get evolutionTrade;

  /// No description provided for @evolutionTradeWith.
  ///
  /// In es, this message translates to:
  /// **'Intercambio con {item}'**
  String evolutionTradeWith(String item);

  /// No description provided for @evolutionDay.
  ///
  /// In es, this message translates to:
  /// **'de día'**
  String get evolutionDay;

  /// No description provided for @evolutionNight.
  ///
  /// In es, this message translates to:
  /// **'de noche'**
  String get evolutionNight;

  /// No description provided for @shareTypes.
  ///
  /// In es, this message translates to:
  /// **'Tipo: {types}'**
  String shareTypes(String types);

  /// No description provided for @shareBaseTotal.
  ///
  /// In es, this message translates to:
  /// **'Total base: {total}'**
  String shareBaseTotal(int total);

  /// No description provided for @shareSource.
  ///
  /// In es, this message translates to:
  /// **'Datos de PokeAPI (pokeapi.co)'**
  String get shareSource;

  /// No description provided for @failureTimeout.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI tardó demasiado en responder.'**
  String get failureTimeout;

  /// No description provided for @failureNetwork.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a Internet.'**
  String get failureNetwork;

  /// No description provided for @failureServiceUnavailable.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI no está disponible por ahora.'**
  String get failureServiceUnavailable;

  /// No description provided for @failureRateLimited.
  ///
  /// In es, this message translates to:
  /// **'Demasiadas solicitudes a PokeAPI; inténtalo más tarde.'**
  String get failureRateLimited;

  /// No description provided for @failureInvalidResponse.
  ///
  /// In es, this message translates to:
  /// **'PokeAPI respondió datos que no se pudieron leer.'**
  String get failureInvalidResponse;

  /// No description provided for @failureStorage.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron leer o guardar los datos locales.'**
  String get failureStorage;

  /// No description provided for @failureUnknown.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar.'**
  String get failureUnknown;

  /// No description provided for @triviaTitle.
  ///
  /// In es, this message translates to:
  /// **'Trivia'**
  String get triviaTitle;

  /// Nombre visible de un tipo de PokeAPI; otros se muestran tal cual.
  ///
  /// In es, this message translates to:
  /// **'{type, select, normal{Normal} fighting{Lucha} flying{Volador} poison{Veneno} ground{Tierra} rock{Roca} bug{Bicho} ghost{Fantasma} steel{Acero} fire{Fuego} water{Agua} grass{Planta} electric{Eléctrico} psychic{Psíquico} ice{Hielo} dragon{Dragón} dark{Siniestro} fairy{Hada} stellar{Astral} unknown{Desconocido} shadow{Oscuro} other{{type}}}'**
  String typeName(String type);

  /// No description provided for @triviaIntro.
  ///
  /// In es, this message translates to:
  /// **'Adivina el Pokémon por su silueta. Tienes 15 segundos por pregunta.'**
  String get triviaIntro;

  /// No description provided for @triviaPlay.
  ///
  /// In es, this message translates to:
  /// **'Jugar'**
  String get triviaPlay;

  /// No description provided for @triviaNotEnough.
  ///
  /// In es, this message translates to:
  /// **'Para jugar sin conexión hacen falta {required} Pokémon con imagen guardada y hay {available}. Se guardan al verlos en el catálogo.'**
  String triviaNotEnough(int required, int available);

  /// No description provided for @triviaLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron leer los Pokémon guardados.'**
  String get triviaLoadError;

  /// No description provided for @triviaQuestionProgress.
  ///
  /// In es, this message translates to:
  /// **'Pregunta {current} de {total}'**
  String triviaQuestionProgress(int current, int total);

  /// No description provided for @triviaScore.
  ///
  /// In es, this message translates to:
  /// **'Puntos: {points}'**
  String triviaScore(int points);

  /// No description provided for @triviaSecondsLeft.
  ///
  /// In es, this message translates to:
  /// **'{seconds} s'**
  String triviaSecondsLeft(int seconds);

  /// No description provided for @triviaSecondsLeftSemantics.
  ///
  /// In es, this message translates to:
  /// **'Quedan {seconds} segundos'**
  String triviaSecondsLeftSemantics(int seconds);

  /// No description provided for @triviaSilhouette.
  ///
  /// In es, this message translates to:
  /// **'Silueta de un Pokémon misterioso'**
  String get triviaSilhouette;

  /// No description provided for @triviaCorrect.
  ///
  /// In es, this message translates to:
  /// **'¡Correcto! +{points} puntos'**
  String triviaCorrect(int points);

  /// No description provided for @triviaWrong.
  ///
  /// In es, this message translates to:
  /// **'Incorrecto. Era {name}.'**
  String triviaWrong(String name);

  /// No description provided for @triviaTimeUp.
  ///
  /// In es, this message translates to:
  /// **'Se acabó el tiempo. Era {name}.'**
  String triviaTimeUp(String name);

  /// No description provided for @triviaCorrectOption.
  ///
  /// In es, this message translates to:
  /// **'Respuesta correcta'**
  String get triviaCorrectOption;

  /// No description provided for @triviaWrongOption.
  ///
  /// In es, this message translates to:
  /// **'Tu respuesta'**
  String get triviaWrongOption;

  /// No description provided for @triviaNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get triviaNext;

  /// No description provided for @triviaSeeResult.
  ///
  /// In es, this message translates to:
  /// **'Ver resultado'**
  String get triviaSeeResult;

  /// No description provided for @triviaFinished.
  ///
  /// In es, this message translates to:
  /// **'¡Partida terminada!'**
  String get triviaFinished;

  /// No description provided for @triviaFinalScore.
  ///
  /// In es, this message translates to:
  /// **'{points} puntos'**
  String triviaFinalScore(int points);

  /// No description provided for @triviaCorrectCount.
  ///
  /// In es, this message translates to:
  /// **'Aciertos: {correct} de {total}'**
  String triviaCorrectCount(int correct, int total);

  /// No description provided for @triviaPlayAgain.
  ///
  /// In es, this message translates to:
  /// **'Jugar otra vez'**
  String get triviaPlayAgain;

  /// No description provided for @triviaRanking.
  ///
  /// In es, this message translates to:
  /// **'Ranking local'**
  String get triviaRanking;

  /// No description provided for @triviaRankingEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay partidas guardadas.'**
  String get triviaRankingEmpty;

  /// No description provided for @triviaRankingError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el ranking.'**
  String get triviaRankingError;

  /// No description provided for @triviaSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el resultado en el ranking.'**
  String get triviaSaveError;

  /// No description provided for @triviaNewResult.
  ///
  /// In es, this message translates to:
  /// **'Nueva'**
  String get triviaNewResult;

  /// No description provided for @achievementsTitle.
  ///
  /// In es, this message translates to:
  /// **'Logros ({unlocked} de {total})'**
  String achievementsTitle(int unlocked, int total);

  /// No description provided for @achievementUnlockedBanner.
  ///
  /// In es, this message translates to:
  /// **'¡Logro desbloqueado!'**
  String get achievementUnlockedBanner;

  /// No description provided for @achievementLocked.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get achievementLocked;

  /// No description provided for @achievementUnlockedOn.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueado el {date}'**
  String achievementUnlockedOn(String date);

  /// No description provided for @achievementFirstGame.
  ///
  /// In es, this message translates to:
  /// **'Primera partida'**
  String get achievementFirstGame;

  /// No description provided for @achievementFirstGameHint.
  ///
  /// In es, this message translates to:
  /// **'Termina tu primera partida.'**
  String get achievementFirstGameHint;

  /// No description provided for @achievementTenGames.
  ///
  /// In es, this message translates to:
  /// **'Entrenador constante'**
  String get achievementTenGames;

  /// No description provided for @achievementTenGamesHint.
  ///
  /// In es, this message translates to:
  /// **'Termina {count} partidas.'**
  String achievementTenGamesHint(int count);

  /// No description provided for @achievementFiftyGames.
  ///
  /// In es, this message translates to:
  /// **'Maestro de la trivia'**
  String get achievementFiftyGames;

  /// No description provided for @achievementFiftyGamesHint.
  ///
  /// In es, this message translates to:
  /// **'Termina {count} partidas.'**
  String achievementFiftyGamesHint(int count);

  /// No description provided for @achievementScore100.
  ///
  /// In es, this message translates to:
  /// **'Cien puntos'**
  String get achievementScore100;

  /// No description provided for @achievementScore100Hint.
  ///
  /// In es, this message translates to:
  /// **'Consigue {points} puntos o más en una partida.'**
  String achievementScore100Hint(int points);

  /// No description provided for @achievementPerfectGame.
  ///
  /// In es, this message translates to:
  /// **'Partida perfecta'**
  String get achievementPerfectGame;

  /// No description provided for @achievementPerfectGameHint.
  ///
  /// In es, this message translates to:
  /// **'Acierta {count} preguntas seguidas.'**
  String achievementPerfectGameHint(int count);

  /// No description provided for @pokemonCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Card'**
  String get pokemonCardTitle;

  /// No description provided for @pokemonCardOpen.
  ///
  /// In es, this message translates to:
  /// **'Crear Pokémon Card'**
  String get pokemonCardOpen;

  /// No description provided for @pokemonCardShare.
  ///
  /// In es, this message translates to:
  /// **'Compartir imagen'**
  String get pokemonCardShare;

  /// No description provided for @pokemonCardError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la imagen.'**
  String get pokemonCardError;

  /// No description provided for @pokemonCardSemantics.
  ///
  /// In es, this message translates to:
  /// **'Pokémon Card de {name}: {types}. {details}'**
  String pokemonCardSemantics(String name, String types, String details);

  /// No description provided for @pokemonCardFooter.
  ///
  /// In es, this message translates to:
  /// **'Pokédex · datos de PokeAPI'**
  String get pokemonCardFooter;

  /// No description provided for @themeMenu.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeMenu;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Tema del sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @detailTabDetails.
  ///
  /// In es, this message translates to:
  /// **'Detalles'**
  String get detailTabDetails;

  /// No description provided for @detailTabStats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get detailTabStats;

  /// No description provided for @category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get category;

  /// No description provided for @noDescription.
  ///
  /// In es, this message translates to:
  /// **'Sin descripción.'**
  String get noDescription;

  /// No description provided for @currentPokemon.
  ///
  /// In es, this message translates to:
  /// **'{name}, Pokémon actual'**
  String currentPokemon(String name);

  /// No description provided for @statShortHp.
  ///
  /// In es, this message translates to:
  /// **'PS'**
  String get statShortHp;

  /// No description provided for @statShortAttack.
  ///
  /// In es, this message translates to:
  /// **'ATQ'**
  String get statShortAttack;

  /// No description provided for @statShortDefense.
  ///
  /// In es, this message translates to:
  /// **'DEF'**
  String get statShortDefense;

  /// No description provided for @statShortSpecialAttack.
  ///
  /// In es, this message translates to:
  /// **'AT.E'**
  String get statShortSpecialAttack;

  /// No description provided for @statShortSpecialDefense.
  ///
  /// In es, this message translates to:
  /// **'DEF.E'**
  String get statShortSpecialDefense;

  /// No description provided for @statShortSpeed.
  ///
  /// In es, this message translates to:
  /// **'VEL'**
  String get statShortSpeed;

  /// No description provided for @catalogSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Busca Pokémon por nombre y usa los filtros para afinar la lista.'**
  String get catalogSubtitle;

  /// No description provided for @catalogSearchHint.
  ///
  /// In es, this message translates to:
  /// **'¿Qué Pokémon buscas?'**
  String get catalogSearchHint;

  /// No description provided for @filters.
  ///
  /// In es, this message translates to:
  /// **'Filtros'**
  String get filters;

  /// No description provided for @filterActive.
  ///
  /// In es, this message translates to:
  /// **'{filter} (activo)'**
  String filterActive(String filter);

  /// No description provided for @drawerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu guía Pokémon, también sin conexión'**
  String get drawerSubtitle;

  /// No description provided for @drawerCatalogHint.
  ///
  /// In es, this message translates to:
  /// **'Explora, busca y filtra'**
  String get drawerCatalogHint;

  /// No description provided for @drawerFavoritesHint.
  ///
  /// In es, this message translates to:
  /// **'Tus Pokémon guardados'**
  String get drawerFavoritesHint;

  /// No description provided for @drawerTriviaHint.
  ///
  /// In es, this message translates to:
  /// **'¿Quién es ese Pokémon?'**
  String get drawerTriviaHint;

  /// No description provided for @drawerFooter.
  ///
  /// In es, this message translates to:
  /// **'Datos de PokeAPI · se guardan en tu teléfono'**
  String get drawerFooter;

  /// No description provided for @triviaHeadline.
  ///
  /// In es, this message translates to:
  /// **'¿Quién es ese Pokémon?'**
  String get triviaHeadline;

  /// No description provided for @triviaRuleQuestions.
  ///
  /// In es, this message translates to:
  /// **'{count} preguntas'**
  String triviaRuleQuestions(int count);

  /// No description provided for @triviaRuleTime.
  ///
  /// In es, this message translates to:
  /// **'{seconds} s por pregunta'**
  String triviaRuleTime(int seconds);

  /// No description provided for @triviaRuleBonus.
  ///
  /// In es, this message translates to:
  /// **'Bonus por rapidez'**
  String get triviaRuleBonus;

  /// No description provided for @triviaStreak.
  ///
  /// In es, this message translates to:
  /// **'Racha de {count}'**
  String triviaStreak(int count);

  /// No description provided for @triviaBestStreak.
  ///
  /// In es, this message translates to:
  /// **'Mejor racha: {count}'**
  String triviaBestStreak(int count);

  /// No description provided for @triviaStars.
  ///
  /// In es, this message translates to:
  /// **'{stars} de 3 estrellas'**
  String triviaStars(int stars);

  /// No description provided for @triviaReveal.
  ///
  /// In es, this message translates to:
  /// **'¡Es {name}!'**
  String triviaReveal(String name);

  /// No description provided for @sortFavoritedAt.
  ///
  /// In es, this message translates to:
  /// **'Agregados recientemente'**
  String get sortFavoritedAt;

  /// No description provided for @favoritesSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Busca entre tus favoritos'**
  String get favoritesSearchHint;

  /// No description provided for @favoritesNoResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún favorito coincide con la búsqueda o los filtros.'**
  String get favoritesNoResults;

  /// No description provided for @connectionDetailsTitle.
  ///
  /// In es, this message translates to:
  /// **'Estado de la conexión'**
  String get connectionDetailsTitle;

  /// No description provided for @connectionDetailsHint.
  ///
  /// In es, this message translates to:
  /// **'Ver detalles de la conexión'**
  String get connectionDetailsHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
