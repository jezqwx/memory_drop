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
  /// **'Регистрация'**
  String get registerTitle;

  /// No description provided for @registerDescription.
  ///
  /// In ru, this message translates to:
  /// **'Создайте аккаунт, чтобы открыть профиль.'**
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

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход в профиль'**
  String get loginTitle;

  /// No description provided for @loginDescription.
  ///
  /// In ru, this message translates to:
  /// **'Войдите с помощью электронной почты и пароля.'**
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

  /// No description provided for @nameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get nameLabel;

  /// No description provided for @themeSystemSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Использовать тему устройства'**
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
  /// **'Места меняются. Воспоминания остаются с вами.'**
  String get homeMomentsSubtitle;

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
