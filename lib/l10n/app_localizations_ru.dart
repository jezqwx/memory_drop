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
  String get dropCloseAction => 'Закрыть воспоминание';

  @override
  String get dropOpenAction => 'Открыть воспоминание';

  @override
  String get dropShareAsCapsule => 'Поделиться как капсулой';

  @override
  String get dropShareLockedTitle => 'Сначала открыть воспоминание?';

  @override
  String get dropShareLockedMessage =>
      'Его содержимое скрыто. Откройте воспоминание, чтобы перенести название и текст в новую подарочную капсулу.';

  @override
  String get dropLockUpdateError =>
      'Не удалось изменить воспоминание. Повторите попытку.';

  @override
  String get giftLocalPhotoNotShared =>
      'Фото остаётся на этом устройстве и не будет добавлено в подарочную капсулу.';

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

  @override
  String get giftCreateAction => 'Создать капсулу';

  @override
  String get giftMyCapsules => 'Мои капсулы';

  @override
  String get giftCreateTitle => 'Создать капсулу';

  @override
  String get giftCreateSubtitle => 'Воспоминание, которое откроют позже';

  @override
  String get giftPreviewTitle => 'Название капсулы';

  @override
  String get giftPreviewHint => 'Название, которое увидит получатель';

  @override
  String get giftPreviewNotice =>
      'Получатель может увидеть название до открытия капсулы. Секрет оставь в сообщении.';

  @override
  String get giftSecretMessage => 'Секретное сообщение';

  @override
  String get giftMessageHint =>
      'Напиши то, что получатель прочитает в будущем…';

  @override
  String get giftOpenDate => 'Дата и время открытия';

  @override
  String get giftChooseDate => 'Выбрать дату';

  @override
  String get giftChooseTime => 'Выбрать время';

  @override
  String get giftLockNotice =>
      'После запечатывания капсулу нельзя будет редактировать. Получатель сможет прочитать сообщение только после выбранной даты и времени.';

  @override
  String get giftSaveDraft => 'Сохранить черновик';

  @override
  String get giftSeal => 'Запечатать капсулу';

  @override
  String get giftDraftSaved => 'Черновик сохранён';

  @override
  String get giftSealedSuccess => 'Капсула запечатана';

  @override
  String get giftDraft => 'Черновик';

  @override
  String get giftSealed => 'Запечатана';

  @override
  String get giftCancelled => 'Отменена';

  @override
  String get giftEmpty => 'Подарочных капсул пока нет';

  @override
  String get giftViewList => 'Смотреть капсулы';

  @override
  String get giftEditDraft => 'Редактировать черновик';

  @override
  String get giftTitleRequired => 'Укажи название капсулы';

  @override
  String get giftMessageRequired => 'Напиши секретное сообщение';

  @override
  String get giftTitleTooLong => 'Название не должно превышать 120 символов';

  @override
  String get giftMessageTooLong =>
      'Сообщение не должно превышать 20 000 символов';

  @override
  String get giftDateRequired => 'Выбери дату и время открытия';

  @override
  String get giftDateInvalid => 'Выбери будущую дату и время';

  @override
  String get giftNotAuthenticated => 'Войди, чтобы создать подарочную капсулу';

  @override
  String get giftPermissionDenied =>
      'Нет доступа к капсуле или её уже нельзя редактировать.';

  @override
  String get giftOffline =>
      'Нет соединения. Подключись к интернету и попробуй снова.';

  @override
  String get giftSaveError => 'Не удалось сохранить капсулу. Попробуй снова.';

  @override
  String get giftDetails => 'Детали капсулы';

  @override
  String get giftOpenOn => 'Откроется';

  @override
  String get giftNoSharingYet =>
      'Выберите получателя, чтобы отправить капсулу.';

  @override
  String get giftInvitationExpired => 'Срок приглашения истёк.';

  @override
  String get giftInvitationRevoked => 'Приглашение отозвано.';

  @override
  String get giftCapsuleLocked => 'Капсула пока закрыта.';

  @override
  String get memoryDropId => 'Memory Drop ID';

  @override
  String get createMemoryDropId => 'Создать ID';

  @override
  String get yourUniqueId => 'Ваш уникальный ID';

  @override
  String get idAlreadyTaken => 'ID уже занят';

  @override
  String get idAvailable => 'ID может быть доступен';

  @override
  String get findUser => 'Найти пользователя';

  @override
  String get whoToSendMemory => 'Кому отправить воспоминание?';

  @override
  String get enterMemoryDropId => 'Введите Memory Drop ID';

  @override
  String get userNotFound => 'Пользователь не найден';

  @override
  String get selectRecipient => 'Выбрать';

  @override
  String get recipientSelected => 'Получатель выбран';

  @override
  String get copyId => 'Скопировать';

  @override
  String get copiedId => 'Скопировано';

  @override
  String get retryAction => 'Повторить';

  @override
  String get noConnection => 'Нет подключения';

  @override
  String get idSetupDescription =>
      'Создайте уникальный ID, чтобы друзья могли находить вас и отправлять воспоминания.';

  @override
  String get idPublicNotice =>
      'Ваш ID доступен другим пользователям Memory Drop для точного поиска.';

  @override
  String get idFormatHint =>
      'От 3 до 20 символов. Первая — буква; затем a–z, 0–9 и _.';

  @override
  String get publicNameOptional => 'Публичное имя (необязательно)';

  @override
  String get idInvalid =>
      'Используйте 3–20 латинских букв, цифр или _, начиная с буквы.';

  @override
  String get idReserved => 'Этот ID недоступен';

  @override
  String get idCreateFailed => 'Не удалось создать ID. Попробуйте ещё раз.';

  @override
  String get idCreated => 'Memory Drop ID создан';

  @override
  String get selectedNotSent =>
      'Получатель выбран. Приглашение ещё не отправлено.';

  @override
  String get chooseRecipient => 'Выбрать получателя';

  @override
  String get giftSendMemory => 'Отправить воспоминание';

  @override
  String get giftSend => 'Отправить';

  @override
  String get giftCancelAction => 'Отмена';

  @override
  String get giftSendConfirmTitle => 'Отправить капсулу?';

  @override
  String giftSendConfirm(String recipient) {
    return 'Отправить капсулу пользователю $recipient?';
  }

  @override
  String get giftSentSuccess => 'Приглашение отправлено';

  @override
  String get giftAlreadySent => 'Приглашение этому человеку уже существует';

  @override
  String get giftCheckingInvitation => 'Проверяем приглашение…';

  @override
  String get giftReceived => 'Полученные';

  @override
  String get giftSent => 'Отправленные';

  @override
  String get giftInboxEmpty =>
      'Здесь появятся воспоминания, которыми с вами поделятся';

  @override
  String get giftSentEmpty => 'Здесь появятся отправленные приглашения';

  @override
  String get giftFrom => 'Отправитель';

  @override
  String get giftTo => 'Получатель';

  @override
  String get giftSenderFallback => 'Пользователь Memory Drop';

  @override
  String get giftInvitationTitle => 'Вам отправили воспоминание';

  @override
  String get giftPending => 'Ожидает принятия';

  @override
  String get giftAccepted => 'Принято';

  @override
  String get giftDeclined => 'Отклонено';

  @override
  String get giftRevoked => 'Отозвано';

  @override
  String get giftAccept => 'Принять';

  @override
  String get giftDecline => 'Отклонить';

  @override
  String get giftRevoke => 'Отозвать приглашение';

  @override
  String get giftRevokeConfirm => 'Отозвать приглашение?';

  @override
  String get giftAcceptedSuccess => 'Воспоминание добавлено в полученные';

  @override
  String get giftDeclinedSuccess => 'Приглашение отклонено';

  @override
  String get giftRevokedSuccess => 'Приглашение отозвано';

  @override
  String get giftLockedUntilDate => 'Закрыта до даты открытия';

  @override
  String get giftCanOpen => 'Можно открыть';

  @override
  String get giftOpenMemory => 'Открыть воспоминание';

  @override
  String get giftWaitingMoment => 'Это воспоминание ждёт своего момента.';

  @override
  String get giftTimeHasCome => 'Время пришло!';

  @override
  String get giftCheckingAccess => 'Проверяем доступ…';

  @override
  String get giftMemoryOpened => 'Воспоминание открыто';

  @override
  String get giftReturnReceived => 'Назад в «Полученные»';

  @override
  String get giftCreatedOn => 'Создано';

  @override
  String get giftOfflineOpening =>
      'Для открытия воспоминания нужно подключение к интернету.';

  @override
  String get giftInvitationMissing => 'Это приглашение больше недоступно.';

  @override
  String giftCountdownDaysHours(int days, int hours) {
    return 'Откроется через $days дн. $hours ч';
  }

  @override
  String giftCountdownHoursMinutes(int hours, int minutes) {
    return 'Откроется через $hours ч $minutes мин';
  }

  @override
  String giftCountdownMinutesSeconds(int minutes, int seconds) {
    return 'Откроется через $minutes мин $seconds сек';
  }

  @override
  String get giftOpeningCondition => 'Откроется в указанную дату';

  @override
  String get giftInvitationStatus => 'Статус приглашения';

  @override
  String get giftShareCapsule => 'Поделиться капсулой';

  @override
  String get giftShareTitle => 'Поделиться воспоминанием';

  @override
  String get giftShareDescription =>
      'Отправьте приглашение человеку, для которого вы создали капсулу.';

  @override
  String get giftViaAccount => 'Через Memory Drop ID';

  @override
  String get giftViaLinkCode => 'Через ссылку или код';

  @override
  String get giftCreateInvitation => 'Создать приглашение';

  @override
  String get giftCopyCode => 'Скопировать код';

  @override
  String get giftCopyLink => 'Скопировать ссылку';

  @override
  String get giftShareLinkAction => 'Поделиться ссылкой';

  @override
  String get giftShareAction => 'Поделиться';

  @override
  String get giftClaimMemory => 'Получить воспоминание';

  @override
  String get giftPasteCode => 'Вставьте код приглашения';

  @override
  String get giftContinue => 'Продолжить';

  @override
  String get giftPaste => 'Вставить';

  @override
  String get giftClear => 'Очистить';

  @override
  String get giftReceiveCapsule => 'Получить капсулу';

  @override
  String get giftClaimConfirm => 'Получить и принять эту капсулу?';

  @override
  String get giftLinkNotice =>
      'Первый, у кого есть этот неадресный код, может забрать приглашение. Отправляйте его только нужному человеку.';

  @override
  String get giftLinkUnavailable =>
      'HTTPS-ссылки пока не настроены. Отправьте код и попросите получателя вставить его в Memory Drop.';

  @override
  String get giftCopied => 'Скопировано';

  @override
  String get giftCodeInvalid => 'Приглашение недействительно.';

  @override
  String get giftAlreadyClaimed => 'Это приглашение уже использовано.';

  @override
  String get giftLinkChannel => 'Через код';

  @override
  String get giftRevokeLink => 'Отозвать ссылку';

  @override
  String get giftShareInstructions =>
      'Откройте Memory Drop → Мои воспоминания → Получить воспоминание и вставьте код:';

  @override
  String get giftTokenExpires => 'Срок действия кода';

  @override
  String get giftClaimedSuccess => 'Воспоминание добавлено в полученные';

  @override
  String get giftPreview => 'Предпросмотр приглашения';

  @override
  String get giftClaimManualHint => 'Вставьте полный код из 32 символов.';

  @override
  String get giftShareFailed =>
      'Не удалось открыть меню отправки. Скопируйте код.';

  @override
  String get giftAwaitingClaim => 'Ожидает получателя';
}
