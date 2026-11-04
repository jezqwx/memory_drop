// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get signInToViewDrops => 'Sign in to see your memories.';

  @override
  String get signInToCreateDrop => 'Sign in to create a memory.';

  @override
  String get favoriteUpdateError =>
      'Could not update favorites. Please try again.';

  @override
  String get createDropError =>
      'Could not save the memory. Check your connection and try again.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerDescription =>
      'Keep meaningful moments in your own account.';

  @override
  String get createAccount => 'Create account';

  @override
  String get noAccountRegister => 'No account? Register';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get fieldRequired => 'Please fill in this field';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get authInvalidEmail => 'Check your email address';

  @override
  String get authInvalidCredential => 'Incorrect email or password';

  @override
  String get authEmailAlreadyInUse => 'This email is already registered';

  @override
  String get authWeakPassword => 'This password is too weak';

  @override
  String get authNetworkError =>
      'No connection. Check your internet and try again';

  @override
  String get authTooManyRequests => 'Too many attempts. Try again later';

  @override
  String get authUnknownError => 'Something went wrong. Please try again';

  @override
  String get welcomeSubtitle => 'Keep the moments that stay with you';

  @override
  String get getStarted => 'Get started';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get noAccount => 'No account?';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get rememberMeAutomatic => 'Sign-in will be saved';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordDescription =>
      'Enter your account email. We\'ll send you a password reset link.';

  @override
  String get sendResetEmail => 'Send email';

  @override
  String get resetEmailSent => 'Password reset email sent. Check your inbox.';

  @override
  String get resetPasswordError =>
      'Could not send the email. Check the address and try again.';

  @override
  String get close => 'Close';

  @override
  String get invalidEmailFormat => 'Enter a valid email address';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get googleSignInError =>
      'Could not sign in with Google. Check your connection and sign-in setup.';

  @override
  String get appName => 'Memory Drop';

  @override
  String get settings => 'Settings';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get systemTheme => 'System';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get appThemeTitle => 'App theme';

  @override
  String get themeLightSubtitle => 'Always use the light theme';

  @override
  String get themeDarkSubtitle => 'Always use the dark theme';

  @override
  String get russianLanguageSubtitle => 'Russian language';

  @override
  String get englishLanguageSubtitle => 'English language';

  @override
  String get notifications => 'Notifications';

  @override
  String get aboutApp => 'About the app';

  @override
  String get helpAndSupport => 'Help and support';

  @override
  String get privacy => 'Privacy';

  @override
  String get notificationsIntro =>
      'Events about your memories are saved on this device. System push notifications are not sent.';

  @override
  String get notificationsEnabled => 'In-app notifications';

  @override
  String get notificationsEnabledDescription =>
      'Save new events in the notification feed';

  @override
  String get notificationsSignIn => 'Sign in to see your notifications.';

  @override
  String get notificationsHistory => 'History';

  @override
  String get notificationsMarkRead => 'Mark as read';

  @override
  String get notificationsClear => 'Clear history';

  @override
  String get notificationsEmpty =>
      'No notifications yet. They appear after you create a memory or change a favorite offline.';

  @override
  String get notificationsLoadError => 'Could not load notifications.';

  @override
  String get notificationCreated => 'Memory saved';

  @override
  String get notificationCreatedBody => 'Tap to open this memory.';

  @override
  String get notificationFavoritePending => 'Favorite saved offline';

  @override
  String get notificationFavoritePendingBody =>
      'The change will sync after the next successful load.';

  @override
  String get notificationFavoriteSynced => 'Favorite synced';

  @override
  String get notificationFavoriteSyncedBody =>
      'The change was saved in the cloud.';

  @override
  String get aboutIntro =>
      'Memory Drop helps you keep meaningful moments with a place, a story and a photo.';

  @override
  String get aboutMemoriesTitle => 'Your moments';

  @override
  String get aboutMemoriesBody =>
      'Create memories, revisit their places on the map and mark favorites.';

  @override
  String get aboutSyncTitle => 'Sync';

  @override
  String get aboutSyncBody =>
      'Your account\'s memories are stored in Firestore. A local copy lets you view them offline; favorite changes are sent later.';

  @override
  String get aboutPhotosTitle => 'Photos';

  @override
  String get aboutPhotosBody =>
      'Photos stay on this device and will not appear on another phone.';

  @override
  String get privacyIntro =>
      'A short guide to where the app keeps your data and which services it uses.';

  @override
  String get privacyAccountTitle => 'Account';

  @override
  String get privacyAccountBody =>
      'Firebase Authentication handles sign-in. The app does not store your password.';

  @override
  String get privacyCloudTitle => 'Cloud memories';

  @override
  String get privacyCloudBody =>
      'Memory text and place are stored in Firestore under your account. Access rules allow only the owner to read and write them.';

  @override
  String get privacyDeviceTitle => 'On this device';

  @override
  String get privacyDeviceBody =>
      'Hive keeps a copy of memories and pending favorite changes separately for each account. Photos and notification history stay on this device.';

  @override
  String get privacyMapsTitle => 'Map and search';

  @override
  String get privacyMapsBody =>
      'Opening the map loads OpenStreetMap tiles. Place searches are sent to Nominatim; location is requested only when you choose to use it.';

  @override
  String get helpConnectionTitle => 'Can\'t save a memory?';

  @override
  String get helpConnectionBody =>
      'Check your connection and sign in. New memories are saved to the cloud, so they cannot be created offline.';

  @override
  String get helpSyncTitle => 'Favorite not synced?';

  @override
  String get helpSyncBody =>
      'Open My memories while online or pull down to refresh. Pending changes stay on your device until they are sent successfully.';

  @override
  String get homeTitle => 'Memory Capsule';

  @override
  String get home => 'Home';

  @override
  String get homeSubtitle => 'Leave a memory somewhere in the world.';

  @override
  String get createDrop => 'Create memory';

  @override
  String get create => 'Create';

  @override
  String get myMemories => 'My memories';

  @override
  String get navigationMemories => 'Memories';

  @override
  String get navigationMemoriesCompact => 'Mine';

  @override
  String get navigationSettingsCompact => 'Prefs';

  @override
  String get profile => 'Profile';

  @override
  String get loginTitle => 'Memory Drop';

  @override
  String get loginDescription => 'Keep the moments that stay with you';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get searchHint => 'Search by title or location';

  @override
  String get searchPlaceholder => 'Search';

  @override
  String get filterMemories => 'Filter memories';

  @override
  String get filterAll => 'All';

  @override
  String get filterFavorites => 'Favorites';

  @override
  String get filterOpen => 'Open';

  @override
  String get filterLocked => 'Locked';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get noMemories => 'No memories yet';

  @override
  String get retry => 'Retry';

  @override
  String get loadError => 'Failed to load memories';

  @override
  String get dropNotFound => 'Memory not found';

  @override
  String get locked => 'Locked';

  @override
  String get available => 'Available';

  @override
  String get dropStatusOpen => 'Open';

  @override
  String get showOnMap => 'Show on map';

  @override
  String get memoryLocationTitle => 'Memory location';

  @override
  String get moreOptions => 'More options';

  @override
  String get dropLockedTitle => 'This memory is still locked';

  @override
  String get dropLockedText => 'The contents of this memory are hidden.';

  @override
  String get dropAvailableTitle => 'Memory available';

  @override
  String get dropAvailableText => 'This memory can already be opened.';

  @override
  String get createTitle => 'Create memory';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get photoOptional => '(optional)';

  @override
  String get photoLocalNotice =>
      'Photos stay on this device. Cloud photo storage requires a paid Firebase plan.';

  @override
  String get choosePhotoSource => 'Choose a photo';

  @override
  String get photoGallery => 'Gallery';

  @override
  String get photoCamera => 'Camera';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get photoPickError => 'Could not open the photo. Please try again.';

  @override
  String get photoTooLarge =>
      'This photo is too large. Choose a smaller image.';

  @override
  String get titleHint => 'For example, Evening by the lake';

  @override
  String get locationHint => 'Enter a location';

  @override
  String get chooseLocation => 'Choose a location';

  @override
  String get searchPlace => 'Search for a place';

  @override
  String get placeSearchTooShort => 'Enter at least 3 characters to search.';

  @override
  String get placeSearchEmpty =>
      'No places found. Try another name or tap the map.';

  @override
  String get placeSearchError =>
      'Could not search places. Check your connection and try again.';

  @override
  String get currentLocation => 'Current location';

  @override
  String get selectedPoint => 'Selected point';

  @override
  String get almaty => 'Almaty';

  @override
  String get selectThisLocation => 'Select this location';

  @override
  String get locationServiceDisabled =>
      'Location services are off. You can select a point on the map.';

  @override
  String get locationPermissionDenied =>
      'Location permission was denied. You can select a point on the map.';

  @override
  String get locationPermissionDeniedForever =>
      'Location access is blocked in device settings. You can select a point on the map.';

  @override
  String get locationUnavailable =>
      'Could not find your location. You can select a point on the map.';

  @override
  String get messageHint => 'Write something about this moment...';

  @override
  String get titleLabel => 'Title';

  @override
  String get locationLabel => 'Location';

  @override
  String get messageLabel => 'Message';

  @override
  String get save => 'Save';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get profileEditDescription =>
      'Enter the full name shown on your profile.';

  @override
  String get profileNameHint => 'Enter your full name';

  @override
  String get totalCount => 'Total';

  @override
  String get profileHelp => 'Help';

  @override
  String get helpIntro =>
      'A quick guide to saving and finding meaningful moments.';

  @override
  String get helpCreateTitle => 'Create a memory';

  @override
  String get helpCreateBody =>
      'Sign in, open Create, then add a title, message and place. An internet connection is needed to save a new memory.';

  @override
  String get helpMapTitle => 'Places on the map';

  @override
  String get helpMapBody =>
      'Search for a place or choose a point on the map. You can open the saved place from the memory details.';

  @override
  String get helpFavoritesTitle => 'Favorites offline';

  @override
  String get helpFavoritesBody =>
      'Tap the heart in the list or details. Your change is saved offline and syncs after the next successful load.';

  @override
  String get helpPhotosTitle => 'Photos';

  @override
  String get helpPhotosBody =>
      'Photos are optional. They stay on this device and do not sync to your other devices.';

  @override
  String get helpAccountTitle => 'Account and data';

  @override
  String get helpAccountBody =>
      'Each account sees only its own memories. Sign in again with the same account to access your cloud data.';

  @override
  String get signOutOfAccount => 'Sign out of account';

  @override
  String get nameLabel => 'Full name';

  @override
  String get themeSystemSubtitle => 'Follow device settings';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get homeHeroDescription =>
      'Keep meaningful words and revisit them whenever you like.';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get createDropSubtitle => 'Leave a new memory';

  @override
  String get myMemoriesSubtitle => 'View saved memories';

  @override
  String get profileSubtitle => 'Activity and memories';

  @override
  String get createDescription => 'Write what you want to leave as a memory.';

  @override
  String get createMemoryButton => 'Save memory';

  @override
  String get homeMomentsTitle => 'Keep your moments';

  @override
  String get homeMomentsSubtitle => 'Small memories make a big story';

  @override
  String get homeGreeting => 'Hello';

  @override
  String get recentMemories => 'Recent memories';

  @override
  String get viewAll => 'View all';

  @override
  String get favoritesCount => 'Favorites';

  @override
  String get profileStats => 'Your memories';

  @override
  String get memoriesCount => 'Memories';

  @override
  String get openedCount => 'Opened';

  @override
  String get lockedCount => 'Locked';

  @override
  String get themeSubtitle => 'System, light or dark';

  @override
  String get languageSubtitle => 'Russian / English';
}
