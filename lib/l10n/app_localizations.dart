import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ru'),
  ];

  /// No description provided for @signInToViewDrops.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы увидеть свои воспоминания.'**
  String get signInToViewDrops;

  /// No description provided for @signInToCreateDrop.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы создать воспоминание.'**
  String get signInToCreateDrop;

  /// No description provided for @favoriteUpdateError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось обновить избранное. Попробуйте ещё раз.'**
  String get favoriteUpdateError;

  /// No description provided for @createDropError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить воспоминание. Проверьте соединение и повторите попытку.'**
  String get createDropError;

  /// No description provided for @emailLabel.
  ///
  /// In ru, this message translates to:
  /// **'Электронная почта'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердите пароль'**
  String get confirmPasswordLabel;

  /// No description provided for @registerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get registerTitle;

  /// No description provided for @registerDescription.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняйте важные моменты в своём аккаунте.'**
  String get registerDescription;

  /// No description provided for @createAccount.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get createAccount;

  /// No description provided for @noAccountRegister.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта? Зарегистрироваться'**
  String get noAccountRegister;

  /// No description provided for @haveAccountSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт? Войти'**
  String get haveAccountSignIn;

  /// No description provided for @fieldRequired.
  ///
  /// In ru, this message translates to:
  /// **'Заполните это поле'**
  String get fieldRequired;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In ru, this message translates to:
  /// **'Пароли не совпадают'**
  String get passwordsDoNotMatch;

  /// No description provided for @authInvalidEmail.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте адрес электронной почты'**
  String get authInvalidEmail;

  /// No description provided for @authInvalidCredential.
  ///
  /// In ru, this message translates to:
  /// **'Неверная почта или пароль'**
  String get authInvalidCredential;

  /// No description provided for @authEmailAlreadyInUse.
  ///
  /// In ru, this message translates to:
  /// **'Эта почта уже зарегистрирована'**
  String get authEmailAlreadyInUse;

  /// No description provided for @authWeakPassword.
  ///
  /// In ru, this message translates to:
  /// **'Пароль слишком простой'**
  String get authWeakPassword;

  /// No description provided for @authNetworkError.
  ///
  /// In ru, this message translates to:
  /// **'Нет соединения. Проверьте интернет и повторите попытку'**
  String get authNetworkError;

  /// No description provided for @authTooManyRequests.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много попыток. Попробуйте позже'**
  String get authTooManyRequests;

  /// No description provided for @authUnknownError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить действие. Попробуйте ещё раз'**
  String get authUnknownError;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняйте моменты, которые всегда с вами'**
  String get welcomeSubtitle;

  /// No description provided for @getStarted.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get getStarted;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In ru, this message translates to:
  /// **'Уже есть аккаунт?'**
  String get alreadyHaveAccount;

  /// No description provided for @noAccount.
  ///
  /// In ru, this message translates to:
  /// **'Нет аккаунта?'**
  String get noAccount;

  /// No description provided for @rememberMe.
  ///
  /// In ru, this message translates to:
  /// **'Запомнить меня'**
  String get rememberMe;

  /// No description provided for @rememberMeAutomatic.
  ///
  /// In ru, this message translates to:
  /// **'Вход сохранится'**
  String get rememberMeAutomatic;

  /// No description provided for @forgotPassword.
  ///
  /// In ru, this message translates to:
  /// **'Забыли пароль?'**
  String get forgotPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In ru, this message translates to:
  /// **'Восстановление пароля'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordDescription.
  ///
  /// In ru, this message translates to:
  /// **'Введите почту аккаунта. Мы отправим ссылку для сброса пароля.'**
  String get resetPasswordDescription;

  /// No description provided for @sendResetEmail.
  ///
  /// In ru, this message translates to:
  /// **'Отправить письмо'**
  String get sendResetEmail;

  /// No description provided for @resetEmailSent.
  ///
  /// In ru, this message translates to:
  /// **'Письмо для восстановления отправлено. Проверьте почту.'**
  String get resetEmailSent;

  /// No description provided for @resetPasswordError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить письмо. Проверьте адрес и попробуйте снова.'**
  String get resetPasswordError;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @invalidEmailFormat.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный адрес электронной почты'**
  String get invalidEmailFormat;

  /// No description provided for @orContinueWith.
  ///
  /// In ru, this message translates to:
  /// **'или продолжить через'**
  String get orContinueWith;

  /// No description provided for @continueWithGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить с Google'**
  String get continueWithGoogle;

  /// No description provided for @googleSignInError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти через Google. Проверьте соединение и настройки входа.'**
  String get googleSignInError;

  /// No description provided for @appName.
  ///
  /// In ru, this message translates to:
  /// **'Memory Drop'**
  String get appName;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @theme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @systemTheme.
  ///
  /// In ru, this message translates to:
  /// **'Системная'**
  String get systemTheme;

  /// No description provided for @lightTheme.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get darkTheme;

  /// No description provided for @appThemeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тема приложения'**
  String get appThemeTitle;

  /// No description provided for @themeLightSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Всегда светлая тема'**
  String get themeLightSubtitle;

  /// No description provided for @themeDarkSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Всегда тёмная тема'**
  String get themeDarkSubtitle;

  /// No description provided for @russianLanguageSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Русский язык'**
  String get russianLanguageSubtitle;

  /// No description provided for @englishLanguageSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'English language'**
  String get englishLanguageSubtitle;

  /// No description provided for @notifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notifications;

  /// No description provided for @aboutApp.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get aboutApp;

  /// No description provided for @helpAndSupport.
  ///
  /// In ru, this message translates to:
  /// **'Помощь и поддержка'**
  String get helpAndSupport;

  /// No description provided for @privacy.
  ///
  /// In ru, this message translates to:
  /// **'Конфиденциальность'**
  String get privacy;

  /// No description provided for @notificationsIntro.
  ///
  /// In ru, this message translates to:
  /// **'Здесь сохраняются события ваших воспоминаний на этом устройстве. Системные push-уведомления не отправляются.'**
  String get notificationsIntro;

  /// No description provided for @notificationsEnabled.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления в приложении'**
  String get notificationsEnabled;

  /// No description provided for @notificationsEnabledDescription.
  ///
  /// In ru, this message translates to:
  /// **'Сохранять новые события в ленте уведомлений'**
  String get notificationsEnabledDescription;

  /// No description provided for @notificationsSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт, чтобы увидеть свои уведомления.'**
  String get notificationsSignIn;

  /// No description provided for @notificationsHistory.
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get notificationsHistory;

  /// No description provided for @notificationsMarkRead.
  ///
  /// In ru, this message translates to:
  /// **'Прочитано'**
  String get notificationsMarkRead;

  /// No description provided for @notificationsClear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить историю'**
  String get notificationsClear;

  /// No description provided for @notificationsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Уведомлений пока нет. Они появятся после создания воспоминания или изменения избранного без сети.'**
  String get notificationsEmpty;

  /// No description provided for @notificationsLoadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить уведомления.'**
  String get notificationsLoadError;

  /// No description provided for @notificationCreated.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминание сохранено'**
  String get notificationCreated;

  /// No description provided for @notificationCreatedBody.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите, чтобы открыть воспоминание.'**
  String get notificationCreatedBody;

  /// No description provided for @notificationFavoritePending.
  ///
  /// In ru, this message translates to:
  /// **'Избранное сохранено без сети'**
  String get notificationFavoritePending;

  /// No description provided for @notificationFavoritePendingBody.
  ///
  /// In ru, this message translates to:
  /// **'Изменение синхронизируется при следующей успешной загрузке.'**
  String get notificationFavoritePendingBody;

  /// No description provided for @notificationFavoriteSynced.
  ///
  /// In ru, this message translates to:
  /// **'Избранное синхронизировано'**
  String get notificationFavoriteSynced;

  /// No description provided for @notificationFavoriteSyncedBody.
  ///
  /// In ru, this message translates to:
  /// **'Изменение сохранено в облаке.'**
  String get notificationFavoriteSyncedBody;

  /// No description provided for @aboutIntro.
  ///
  /// In ru, this message translates to:
  /// **'Memory Drop помогает сохранять важные моменты вместе с местом, историей и фотографией.'**
  String get aboutIntro;

  /// No description provided for @aboutMemoriesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваши моменты'**
  String get aboutMemoriesTitle;

  /// No description provided for @aboutMemoriesBody.
  ///
  /// In ru, this message translates to:
  /// **'Создавайте воспоминания, открывайте их на карте и отмечайте избранное.'**
  String get aboutMemoriesBody;

  /// No description provided for @aboutSyncTitle.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация'**
  String get aboutSyncTitle;

  /// No description provided for @aboutSyncBody.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминания аккаунта хранятся в Firestore. Локальная копия помогает просматривать их без сети; изменения избранного отправляются позже.'**
  String get aboutSyncBody;

  /// No description provided for @aboutPhotosTitle.
  ///
  /// In ru, this message translates to:
  /// **'Фотографии'**
  String get aboutPhotosTitle;

  /// No description provided for @aboutPhotosBody.
  ///
  /// In ru, this message translates to:
  /// **'Фотографии хранятся только на этом устройстве и не появятся на другом телефоне.'**
  String get aboutPhotosBody;

  /// No description provided for @privacyIntro.
  ///
  /// In ru, this message translates to:
  /// **'Кратко о том, где приложение хранит ваши данные и какие сервисы использует.'**
  String get privacyIntro;

  /// No description provided for @privacyAccountTitle.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get privacyAccountTitle;

  /// No description provided for @privacyAccountBody.
  ///
  /// In ru, this message translates to:
  /// **'Для входа используется Firebase Authentication. Пароль не хранится в приложении.'**
  String get privacyAccountBody;

  /// No description provided for @privacyCloudTitle.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминания в облаке'**
  String get privacyCloudTitle;

  /// No description provided for @privacyCloudBody.
  ///
  /// In ru, this message translates to:
  /// **'Текст и место воспоминания хранятся в Firestore по пути вашего аккаунта. Правила доступа разрешают чтение и запись только владельцу.'**
  String get privacyCloudBody;

  /// No description provided for @privacyDeviceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Данные на устройстве'**
  String get privacyDeviceTitle;

  /// No description provided for @privacyDeviceBody.
  ///
  /// In ru, this message translates to:
  /// **'Hive хранит копию воспоминаний и очередь изменений избранного отдельно для каждого аккаунта. Фотографии и история уведомлений остаются на этом устройстве.'**
  String get privacyDeviceBody;

  /// No description provided for @privacyMapsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карта и поиск'**
  String get privacyMapsTitle;

  /// No description provided for @privacyMapsBody.
  ///
  /// In ru, this message translates to:
  /// **'При открытии карты загружаются плитки OpenStreetMap. Поисковые запросы мест отправляются в Nominatim; геопозиция запрашивается только при вашем действии.'**
  String get privacyMapsBody;

  /// No description provided for @helpConnectionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не получается сохранить воспоминание?'**
  String get helpConnectionTitle;

  /// No description provided for @helpConnectionBody.
  ///
  /// In ru, this message translates to:
  /// **'Проверьте интернет и войдите в аккаунт. Новое воспоминание сохраняется в облаке, поэтому без сети его создать нельзя.'**
  String get helpConnectionBody;

  /// No description provided for @helpSyncTitle.
  ///
  /// In ru, this message translates to:
  /// **'Избранное не синхронизировалось?'**
  String get helpSyncTitle;

  /// No description provided for @helpSyncBody.
  ///
  /// In ru, this message translates to:
  /// **'Откройте «Мои воспоминания» с интернетом или потяните список вниз. Отложенные изменения останутся на устройстве до успешной отправки.'**
  String get helpSyncBody;

  /// No description provided for @homeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Капсула воспоминаний'**
  String get homeTitle;

  /// No description provided for @home.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get home;

  /// No description provided for @homeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Оставь воспоминание где-нибудь в мире.'**
  String get homeSubtitle;

  /// No description provided for @createDrop.
  ///
  /// In ru, this message translates to:
  /// **'Создать воспоминание'**
  String get createDrop;

  /// No description provided for @create.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get create;

  /// No description provided for @myMemories.
  ///
  /// In ru, this message translates to:
  /// **'Мои воспоминания'**
  String get myMemories;

  /// No description provided for @navigationMemories.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминания'**
  String get navigationMemories;

  /// No description provided for @navigationMemoriesCompact.
  ///
  /// In ru, this message translates to:
  /// **'Мои'**
  String get navigationMemoriesCompact;

  /// No description provided for @navigationSettingsCompact.
  ///
  /// In ru, this message translates to:
  /// **'Настр.'**
  String get navigationSettingsCompact;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Memory Drop'**
  String get loginTitle;

  /// No description provided for @loginDescription.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняйте моменты, которые всегда с вами'**
  String get loginDescription;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get signOut;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по названию или месту'**
  String get searchHint;

  /// No description provided for @searchPlaceholder.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get searchPlaceholder;

  /// No description provided for @filterMemories.
  ///
  /// In ru, this message translates to:
  /// **'Фильтр воспоминаний'**
  String get filterMemories;

  /// No description provided for @filterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterAll;

  /// No description provided for @filterFavorites.
  ///
  /// In ru, this message translates to:
  /// **'Избранные'**
  String get filterFavorites;

  /// No description provided for @filterOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открытые'**
  String get filterOpen;

  /// No description provided for @filterLocked.
  ///
  /// In ru, this message translates to:
  /// **'Закрытые'**
  String get filterLocked;

  /// No description provided for @nothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get nothingFound;

  /// No description provided for @noMemories.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминаний пока нет'**
  String get noMemories;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @loadError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить воспоминания'**
  String get loadError;

  /// No description provided for @dropNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминание не найдено'**
  String get dropNotFound;

  /// No description provided for @locked.
  ///
  /// In ru, this message translates to:
  /// **'Закрыто'**
  String get locked;

  /// No description provided for @available.
  ///
  /// In ru, this message translates to:
  /// **'Доступно'**
  String get available;

  /// No description provided for @dropStatusOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыто'**
  String get dropStatusOpen;

  /// No description provided for @showOnMap.
  ///
  /// In ru, this message translates to:
  /// **'Показать на карте'**
  String get showOnMap;

  /// No description provided for @memoryLocationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Место воспоминания'**
  String get memoryLocationTitle;

  /// No description provided for @moreOptions.
  ///
  /// In ru, this message translates to:
  /// **'Дополнительно'**
  String get moreOptions;

  /// No description provided for @dropLockedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Это воспоминание пока закрыто'**
  String get dropLockedTitle;

  /// No description provided for @dropLockedText.
  ///
  /// In ru, this message translates to:
  /// **'Содержимое этого воспоминания скрыто.'**
  String get dropLockedText;

  /// No description provided for @dropAvailableTitle.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминание доступно'**
  String get dropAvailableTitle;

  /// No description provided for @dropAvailableText.
  ///
  /// In ru, this message translates to:
  /// **'Это воспоминание уже можно открыть.'**
  String get dropAvailableText;

  /// No description provided for @createTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создать воспоминание'**
  String get createTitle;

  /// No description provided for @addPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get addPhoto;

  /// No description provided for @photoOptional.
  ///
  /// In ru, this message translates to:
  /// **'(необязательно)'**
  String get photoOptional;

  /// No description provided for @photoLocalNotice.
  ///
  /// In ru, this message translates to:
  /// **'Фото хранится только на этом устройстве. Облачное хранение фото требует платного тарифа Firebase.'**
  String get photoLocalNotice;

  /// No description provided for @choosePhotoSource.
  ///
  /// In ru, this message translates to:
  /// **'Выберите фото'**
  String get choosePhotoSource;

  /// No description provided for @photoGallery.
  ///
  /// In ru, this message translates to:
  /// **'Галерея'**
  String get photoGallery;

  /// No description provided for @photoCamera.
  ///
  /// In ru, this message translates to:
  /// **'Камера'**
  String get photoCamera;

  /// No description provided for @changePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Заменить фото'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Удалить фото'**
  String get removePhoto;

  /// No description provided for @photoPickError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть фото. Попробуйте ещё раз.'**
  String get photoPickError;

  /// No description provided for @photoTooLarge.
  ///
  /// In ru, this message translates to:
  /// **'Фото слишком большое. Выберите изображение меньшего размера.'**
  String get photoTooLarge;

  /// No description provided for @titleHint.
  ///
  /// In ru, this message translates to:
  /// **'Например, Вечер у озера'**
  String get titleHint;

  /// No description provided for @locationHint.
  ///
  /// In ru, this message translates to:
  /// **'Указать место'**
  String get locationHint;

  /// No description provided for @chooseLocation.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать место'**
  String get chooseLocation;

  /// No description provided for @searchPlace.
  ///
  /// In ru, this message translates to:
  /// **'Поиск места'**
  String get searchPlace;

  /// No description provided for @placeSearchTooShort.
  ///
  /// In ru, this message translates to:
  /// **'Введите минимум 3 символа для поиска.'**
  String get placeSearchTooShort;

  /// No description provided for @placeSearchEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Место не найдено. Измените запрос или выберите точку на карте.'**
  String get placeSearchEmpty;

  /// No description provided for @placeSearchError.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось найти место. Проверьте интернет и повторите попытку.'**
  String get placeSearchError;

  /// No description provided for @currentLocation.
  ///
  /// In ru, this message translates to:
  /// **'Текущее местоположение'**
  String get currentLocation;

  /// No description provided for @selectedPoint.
  ///
  /// In ru, this message translates to:
  /// **'Выбранная точка'**
  String get selectedPoint;

  /// No description provided for @almaty.
  ///
  /// In ru, this message translates to:
  /// **'Алматы'**
  String get almaty;

  /// No description provided for @selectThisLocation.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать это место'**
  String get selectThisLocation;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In ru, this message translates to:
  /// **'Геолокация выключена. Вы можете выбрать точку на карте.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In ru, this message translates to:
  /// **'Доступ к геолокации отклонён. Вы можете выбрать точку на карте.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In ru, this message translates to:
  /// **'Доступ к геолокации заблокирован в настройках устройства. Вы можете выбрать точку на карте.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось определить местоположение. Вы можете выбрать точку на карте.'**
  String get locationUnavailable;

  /// No description provided for @messageHint.
  ///
  /// In ru, this message translates to:
  /// **'Напишите что-то об этом моменте...'**
  String get messageHint;

  /// No description provided for @titleLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get titleLabel;

  /// No description provided for @locationLabel.
  ///
  /// In ru, this message translates to:
  /// **'Место'**
  String get locationLabel;

  /// No description provided for @messageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение'**
  String get messageLabel;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @profileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @profileEditDescription.
  ///
  /// In ru, this message translates to:
  /// **'Укажите ФИО, которое будет отображаться в профиле.'**
  String get profileEditDescription;

  /// No description provided for @profileNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Введите ФИО'**
  String get profileNameHint;

  /// No description provided for @totalCount.
  ///
  /// In ru, this message translates to:
  /// **'Всего'**
  String get totalCount;

  /// No description provided for @profileHelp.
  ///
  /// In ru, this message translates to:
  /// **'Помощь'**
  String get profileHelp;

  /// No description provided for @helpIntro.
  ///
  /// In ru, this message translates to:
  /// **'Коротко о том, как сохранить и найти важные моменты.'**
  String get helpIntro;

  /// No description provided for @helpCreateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Создание воспоминания'**
  String get helpCreateTitle;

  /// No description provided for @helpCreateBody.
  ///
  /// In ru, this message translates to:
  /// **'Войдите в аккаунт, откройте «Создать», добавьте название, сообщение и место. Для сохранения нового воспоминания нужен интернет.'**
  String get helpCreateBody;

  /// No description provided for @helpMapTitle.
  ///
  /// In ru, this message translates to:
  /// **'Место на карте'**
  String get helpMapTitle;

  /// No description provided for @helpMapBody.
  ///
  /// In ru, this message translates to:
  /// **'Найдите место поиском или выберите точку на карте. Сохранённое место можно открыть из деталей воспоминания.'**
  String get helpMapBody;

  /// No description provided for @helpFavoritesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Избранное без интернета'**
  String get helpFavoritesTitle;

  /// No description provided for @helpFavoritesBody.
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на сердце в списке или деталях. Изменение сохранится без сети и синхронизируется при следующей успешной загрузке.'**
  String get helpFavoritesBody;

  /// No description provided for @helpPhotosTitle.
  ///
  /// In ru, this message translates to:
  /// **'Фотографии'**
  String get helpPhotosTitle;

  /// No description provided for @helpPhotosBody.
  ///
  /// In ru, this message translates to:
  /// **'Фото необязательно. Оно хранится только на этом устройстве и не синхронизируется с другими устройствами.'**
  String get helpPhotosBody;

  /// No description provided for @helpAccountTitle.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт и данные'**
  String get helpAccountTitle;

  /// No description provided for @helpAccountBody.
  ///
  /// In ru, this message translates to:
  /// **'Каждый аккаунт видит только свои воспоминания. После повторного входа тем же аккаунтом облачные данные снова появятся.'**
  String get helpAccountBody;

  /// No description provided for @signOutOfAccount.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта'**
  String get signOutOfAccount;

  /// No description provided for @nameLabel.
  ///
  /// In ru, this message translates to:
  /// **'ФИО'**
  String get nameLabel;

  /// No description provided for @themeSystemSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Следовать настройкам устройства'**
  String get themeSystemSubtitle;

  /// No description provided for @russian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get russian;

  /// No description provided for @english.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @homeHeroDescription.
  ///
  /// In ru, this message translates to:
  /// **'Сохраните важные слова и возвращайтесь к ним в любое время.'**
  String get homeHeroDescription;

  /// No description provided for @quickActions.
  ///
  /// In ru, this message translates to:
  /// **'Быстрые действия'**
  String get quickActions;

  /// No description provided for @createDropSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Оставить новое воспоминание'**
  String get createDropSubtitle;

  /// No description provided for @myMemoriesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Просмотреть сохраненные воспоминания'**
  String get myMemoriesSubtitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Активность и воспоминания'**
  String get profileSubtitle;

  /// No description provided for @createDescription.
  ///
  /// In ru, this message translates to:
  /// **'Напишите то, что хотите оставить на память.'**
  String get createDescription;

  /// No description provided for @createMemoryButton.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить воспоминание'**
  String get createMemoryButton;

  /// No description provided for @homeMomentsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Сохраняйте моменты'**
  String get homeMomentsTitle;

  /// No description provided for @homeMomentsSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Маленькие воспоминания делают большую историю'**
  String get homeMomentsSubtitle;

  /// No description provided for @homeGreeting.
  ///
  /// In ru, this message translates to:
  /// **'Привет'**
  String get homeGreeting;

  /// No description provided for @recentMemories.
  ///
  /// In ru, this message translates to:
  /// **'Недавние воспоминания'**
  String get recentMemories;

  /// No description provided for @viewAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get viewAll;

  /// No description provided for @favoritesCount.
  ///
  /// In ru, this message translates to:
  /// **'Избранное'**
  String get favoritesCount;

  /// No description provided for @profileStats.
  ///
  /// In ru, this message translates to:
  /// **'Ваши воспоминания'**
  String get profileStats;

  /// No description provided for @memoriesCount.
  ///
  /// In ru, this message translates to:
  /// **'Воспоминания'**
  String get memoriesCount;

  /// No description provided for @openedCount.
  ///
  /// In ru, this message translates to:
  /// **'Открыто'**
  String get openedCount;

  /// No description provided for @lockedCount.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировано'**
  String get lockedCount;

  /// No description provided for @themeSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Системная, светлая или тёмная'**
  String get themeSubtitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Русский / English'**
  String get languageSubtitle;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
