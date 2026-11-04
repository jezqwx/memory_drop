// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get signInToViewDrops => 'Войдите, чтобы увидеть свои воспоминания.';

  @override
  String get signInToCreateDrop => 'Войдите, чтобы создать воспоминание.';

  @override
  String get favoriteUpdateError =>
      'Не удалось обновить избранное. Попробуйте ещё раз.';

  @override
  String get createDropError =>
      'Не удалось сохранить воспоминание. Проверьте соединение и повторите попытку.';

  @override
  String get emailLabel => 'Электронная почта';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get confirmPasswordLabel => 'Подтвердите пароль';

  @override
  String get registerTitle => 'Создать аккаунт';

  @override
  String get registerDescription =>
      'Сохраняйте важные моменты в своём аккаунте.';

  @override
  String get createAccount => 'Зарегистрироваться';

  @override
  String get noAccountRegister => 'Нет аккаунта? Зарегистрироваться';

  @override
  String get haveAccountSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get fieldRequired => 'Заполните это поле';

  @override
  String get passwordsDoNotMatch => 'Пароли не совпадают';

  @override
  String get authInvalidEmail => 'Проверьте адрес электронной почты';

  @override
  String get authInvalidCredential => 'Неверная почта или пароль';

  @override
  String get authEmailAlreadyInUse => 'Эта почта уже зарегистрирована';

  @override
  String get authWeakPassword => 'Пароль слишком простой';

  @override
  String get authNetworkError =>
      'Нет соединения. Проверьте интернет и повторите попытку';

  @override
  String get authTooManyRequests => 'Слишком много попыток. Попробуйте позже';

  @override
  String get authUnknownError =>
      'Не удалось выполнить действие. Попробуйте ещё раз';

  @override
  String get welcomeSubtitle => 'Сохраняйте моменты, которые всегда с вами';

  @override
  String get getStarted => 'Начать';

  @override
  String get alreadyHaveAccount => 'Уже есть аккаунт?';

  @override
  String get noAccount => 'Нет аккаунта?';

  @override
  String get rememberMe => 'Запомнить меня';

  @override
  String get rememberMeAutomatic => 'Вход сохранится';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get resetPasswordTitle => 'Восстановление пароля';

  @override
  String get resetPasswordDescription =>
      'Введите почту аккаунта. Мы отправим ссылку для сброса пароля.';

  @override
  String get sendResetEmail => 'Отправить письмо';

  @override
  String get resetEmailSent =>
      'Письмо для восстановления отправлено. Проверьте почту.';

  @override
  String get resetPasswordError =>
      'Не удалось отправить письмо. Проверьте адрес и попробуйте снова.';

  @override
  String get close => 'Закрыть';

  @override
  String get invalidEmailFormat => 'Введите корректный адрес электронной почты';

  @override
  String get orContinueWith => 'или продолжить через';

  @override
  String get continueWithGoogle => 'Продолжить с Google';

  @override
  String get googleSignInError =>
      'Не удалось войти через Google. Проверьте соединение и настройки входа.';

  @override
  String get appName => 'Memory Drop';

  @override
  String get settings => 'Настройки';

  @override
  String get theme => 'Тема';

  @override
  String get language => 'Язык';

  @override
  String get systemTheme => 'Системная';

  @override
  String get lightTheme => 'Светлая';

  @override
  String get darkTheme => 'Тёмная';

  @override
  String get appThemeTitle => 'Тема приложения';

  @override
  String get themeLightSubtitle => 'Всегда светлая тема';

  @override
  String get themeDarkSubtitle => 'Всегда тёмная тема';

  @override
  String get russianLanguageSubtitle => 'Русский язык';

  @override
  String get englishLanguageSubtitle => 'English language';

  @override
  String get notifications => 'Уведомления';

  @override
  String get aboutApp => 'О приложении';

  @override
  String get helpAndSupport => 'Помощь и поддержка';

  @override
  String get privacy => 'Конфиденциальность';

  @override
  String get notificationsIntro =>
      'Здесь сохраняются события ваших воспоминаний на этом устройстве. Системные push-уведомления не отправляются.';

  @override
  String get notificationsEnabled => 'Уведомления в приложении';

  @override
  String get notificationsEnabledDescription =>
      'Сохранять новые события в ленте уведомлений';

  @override
  String get notificationsSignIn =>
      'Войдите в аккаунт, чтобы увидеть свои уведомления.';

  @override
  String get notificationsHistory => 'История';

  @override
  String get notificationsMarkRead => 'Прочитано';

  @override
  String get notificationsClear => 'Очистить историю';

  @override
  String get notificationsEmpty =>
      'Уведомлений пока нет. Они появятся после создания воспоминания или изменения избранного без сети.';

  @override
  String get notificationsLoadError => 'Не удалось загрузить уведомления.';

  @override
  String get notificationCreated => 'Воспоминание сохранено';

  @override
  String get notificationCreatedBody => 'Нажмите, чтобы открыть воспоминание.';

  @override
  String get notificationFavoritePending => 'Избранное сохранено без сети';

  @override
  String get notificationFavoritePendingBody =>
      'Изменение синхронизируется при следующей успешной загрузке.';

  @override
  String get notificationFavoriteSynced => 'Избранное синхронизировано';

  @override
  String get notificationFavoriteSyncedBody => 'Изменение сохранено в облаке.';

  @override
  String get aboutIntro =>
      'Memory Drop помогает сохранять важные моменты вместе с местом, историей и фотографией.';

  @override
  String get aboutMemoriesTitle => 'Ваши моменты';

  @override
  String get aboutMemoriesBody =>
      'Создавайте воспоминания, открывайте их на карте и отмечайте избранное.';

  @override
  String get aboutSyncTitle => 'Синхронизация';

  @override
  String get aboutSyncBody =>
      'Воспоминания аккаунта хранятся в Firestore. Локальная копия помогает просматривать их без сети; изменения избранного отправляются позже.';

  @override
  String get aboutPhotosTitle => 'Фотографии';

  @override
  String get aboutPhotosBody =>
      'Фотографии хранятся только на этом устройстве и не появятся на другом телефоне.';

  @override
  String get privacyIntro =>
      'Кратко о том, где приложение хранит ваши данные и какие сервисы использует.';

  @override
  String get privacyAccountTitle => 'Аккаунт';

  @override
  String get privacyAccountBody =>
      'Для входа используется Firebase Authentication. Пароль не хранится в приложении.';

  @override
  String get privacyCloudTitle => 'Воспоминания в облаке';

  @override
  String get privacyCloudBody =>
      'Текст и место воспоминания хранятся в Firestore по пути вашего аккаунта. Правила доступа разрешают чтение и запись только владельцу.';

  @override
  String get privacyDeviceTitle => 'Данные на устройстве';

  @override
  String get privacyDeviceBody =>
      'Hive хранит копию воспоминаний и очередь изменений избранного отдельно для каждого аккаунта. Фотографии и история уведомлений остаются на этом устройстве.';

  @override
  String get privacyMapsTitle => 'Карта и поиск';

  @override
  String get privacyMapsBody =>
      'При открытии карты загружаются плитки OpenStreetMap. Поисковые запросы мест отправляются в Nominatim; геопозиция запрашивается только при вашем действии.';

  @override
  String get helpConnectionTitle => 'Не получается сохранить воспоминание?';

  @override
  String get helpConnectionBody =>
      'Проверьте интернет и войдите в аккаунт. Новое воспоминание сохраняется в облаке, поэтому без сети его создать нельзя.';

  @override
  String get helpSyncTitle => 'Избранное не синхронизировалось?';

  @override
  String get helpSyncBody =>
      'Откройте «Мои воспоминания» с интернетом или потяните список вниз. Отложенные изменения останутся на устройстве до успешной отправки.';

  @override
  String get homeTitle => 'Капсула воспоминаний';

  @override
  String get home => 'Главная';

  @override
  String get homeSubtitle => 'Оставь воспоминание где-нибудь в мире.';

  @override
  String get createDrop => 'Создать воспоминание';

  @override
  String get create => 'Создать';

  @override
  String get myMemories => 'Мои воспоминания';

  @override
  String get navigationMemories => 'Воспоминания';

  @override
  String get navigationMemoriesCompact => 'Мои';

  @override
  String get navigationSettingsCompact => 'Настр.';

  @override
  String get profile => 'Профиль';

  @override
  String get loginTitle => 'Memory Drop';

  @override
  String get loginDescription => 'Сохраняйте моменты, которые всегда с вами';

  @override
  String get signIn => 'Войти';

  @override
  String get signOut => 'Выйти';

  @override
  String get searchHint => 'Поиск по названию или месту';

  @override
  String get searchPlaceholder => 'Поиск';

  @override
  String get filterMemories => 'Фильтр воспоминаний';

  @override
  String get filterAll => 'Все';

  @override
  String get filterFavorites => 'Избранные';

  @override
  String get filterOpen => 'Открытые';

  @override
  String get filterLocked => 'Закрытые';

  @override
  String get nothingFound => 'Ничего не найдено';

  @override
  String get noMemories => 'Воспоминаний пока нет';

  @override
  String get retry => 'Повторить';

  @override
  String get loadError => 'Не удалось загрузить воспоминания';

  @override
  String get dropNotFound => 'Воспоминание не найдено';

  @override
  String get locked => 'Закрыто';

  @override
  String get available => 'Доступно';

  @override
  String get dropStatusOpen => 'Открыто';

  @override
  String get showOnMap => 'Показать на карте';

  @override
  String get memoryLocationTitle => 'Место воспоминания';

  @override
  String get moreOptions => 'Дополнительно';

  @override
  String get dropLockedTitle => 'Это воспоминание пока закрыто';

  @override
  String get dropLockedText => 'Содержимое этого воспоминания скрыто.';

  @override
  String get dropAvailableTitle => 'Воспоминание доступно';

  @override
  String get dropAvailableText => 'Это воспоминание уже можно открыть.';

  @override
  String get createTitle => 'Создать воспоминание';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get photoOptional => '(необязательно)';

  @override
  String get photoLocalNotice =>
      'Фото хранится только на этом устройстве. Облачное хранение фото требует платного тарифа Firebase.';

  @override
  String get choosePhotoSource => 'Выберите фото';

  @override
  String get photoGallery => 'Галерея';

  @override
  String get photoCamera => 'Камера';

  @override
  String get changePhoto => 'Заменить фото';

  @override
  String get removePhoto => 'Удалить фото';

  @override
  String get photoPickError => 'Не удалось открыть фото. Попробуйте ещё раз.';

  @override
  String get photoTooLarge =>
      'Фото слишком большое. Выберите изображение меньшего размера.';

  @override
  String get titleHint => 'Например, Вечер у озера';

  @override
  String get locationHint => 'Указать место';

  @override
  String get chooseLocation => 'Выбрать место';

  @override
  String get searchPlace => 'Поиск места';

  @override
  String get placeSearchTooShort => 'Введите минимум 3 символа для поиска.';

  @override
  String get placeSearchEmpty =>
      'Место не найдено. Измените запрос или выберите точку на карте.';

  @override
  String get placeSearchError =>
      'Не удалось найти место. Проверьте интернет и повторите попытку.';

  @override
  String get currentLocation => 'Текущее местоположение';

  @override
  String get selectedPoint => 'Выбранная точка';

  @override
  String get almaty => 'Алматы';

  @override
  String get selectThisLocation => 'Выбрать это место';

  @override
  String get locationServiceDisabled =>
      'Геолокация выключена. Вы можете выбрать точку на карте.';

  @override
  String get locationPermissionDenied =>
      'Доступ к геолокации отклонён. Вы можете выбрать точку на карте.';

  @override
  String get locationPermissionDeniedForever =>
      'Доступ к геолокации заблокирован в настройках устройства. Вы можете выбрать точку на карте.';

  @override
  String get locationUnavailable =>
      'Не удалось определить местоположение. Вы можете выбрать точку на карте.';

  @override
  String get messageHint => 'Напишите что-то об этом моменте...';

  @override
  String get titleLabel => 'Название';

  @override
  String get locationLabel => 'Место';

  @override
  String get messageLabel => 'Сообщение';

  @override
  String get save => 'Сохранить';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get profileEditDescription =>
      'Укажите ФИО, которое будет отображаться в профиле.';

  @override
  String get profileNameHint => 'Введите ФИО';

  @override
  String get totalCount => 'Всего';

  @override
  String get profileHelp => 'Помощь';

  @override
  String get helpIntro =>
      'Коротко о том, как сохранить и найти важные моменты.';

  @override
  String get helpCreateTitle => 'Создание воспоминания';

  @override
  String get helpCreateBody =>
      'Войдите в аккаунт, откройте «Создать», добавьте название, сообщение и место. Для сохранения нового воспоминания нужен интернет.';

  @override
  String get helpMapTitle => 'Место на карте';

  @override
  String get helpMapBody =>
      'Найдите место поиском или выберите точку на карте. Сохранённое место можно открыть из деталей воспоминания.';

  @override
  String get helpFavoritesTitle => 'Избранное без интернета';

  @override
  String get helpFavoritesBody =>
      'Нажмите на сердце в списке или деталях. Изменение сохранится без сети и синхронизируется при следующей успешной загрузке.';

  @override
  String get helpPhotosTitle => 'Фотографии';

  @override
  String get helpPhotosBody =>
      'Фото необязательно. Оно хранится только на этом устройстве и не синхронизируется с другими устройствами.';

  @override
  String get helpAccountTitle => 'Аккаунт и данные';

  @override
  String get helpAccountBody =>
      'Каждый аккаунт видит только свои воспоминания. После повторного входа тем же аккаунтом облачные данные снова появятся.';

  @override
  String get signOutOfAccount => 'Выйти из аккаунта';

  @override
  String get nameLabel => 'ФИО';

  @override
  String get themeSystemSubtitle => 'Следовать настройкам устройства';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get homeHeroDescription =>
      'Сохраните важные слова и возвращайтесь к ним в любое время.';

  @override
  String get quickActions => 'Быстрые действия';

  @override
  String get createDropSubtitle => 'Оставить новое воспоминание';

  @override
  String get myMemoriesSubtitle => 'Просмотреть сохраненные воспоминания';

  @override
  String get profileSubtitle => 'Активность и воспоминания';

  @override
  String get createDescription => 'Напишите то, что хотите оставить на память.';

  @override
  String get createMemoryButton => 'Сохранить воспоминание';

  @override
  String get homeMomentsTitle => 'Сохраняйте моменты';

  @override
  String get homeMomentsSubtitle =>
      'Маленькие воспоминания делают большую историю';

  @override
  String get homeGreeting => 'Привет';

  @override
  String get recentMemories => 'Недавние воспоминания';

  @override
  String get viewAll => 'Все';

  @override
  String get favoritesCount => 'Избранное';

  @override
  String get profileStats => 'Ваши воспоминания';

  @override
  String get memoriesCount => 'Воспоминания';

  @override
  String get openedCount => 'Открыто';

  @override
  String get lockedCount => 'Заблокировано';

  @override
  String get themeSubtitle => 'Системная, светлая или тёмная';

  @override
  String get languageSubtitle => 'Русский / English';
}
