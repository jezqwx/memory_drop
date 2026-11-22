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
  String get dropCloseAction => 'Close memory';

  @override
  String get dropOpenAction => 'Open memory';

  @override
  String get dropShareAsCapsule => 'Share as a capsule';

  @override
  String get dropShareLockedTitle => 'Open this memory first?';

  @override
  String get dropShareLockedMessage =>
      'Its contents are hidden. Open the memory to copy its title and text into a new gift capsule.';

  @override
  String get dropLockUpdateError => 'Could not update this memory. Try again.';

  @override
  String get giftLocalPhotoNotShared =>
      'The photo stays on this device and will not be included in the gift capsule.';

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

  @override
  String get giftCreateAction => 'Create capsule';

  @override
  String get giftMyCapsules => 'My capsules';

  @override
  String get giftCreateTitle => 'Create capsule';

  @override
  String get giftCreateSubtitle => 'A memory for someone to open later';

  @override
  String get giftPreviewTitle => 'Capsule title';

  @override
  String get giftPreviewHint => 'A title the recipient may see';

  @override
  String get giftPreviewNotice =>
      'The recipient may see this title before opening the capsule. Keep the secret in the message.';

  @override
  String get giftSecretMessage => 'Secret message';

  @override
  String get giftMessageHint =>
      'Write what the recipient will read in the future…';

  @override
  String get giftOpenDate => 'Opening date and time';

  @override
  String get giftChooseDate => 'Choose date';

  @override
  String get giftChooseTime => 'Choose time';

  @override
  String get giftLockNotice =>
      'After sealing, the capsule cannot be edited. The recipient can read the message only after the selected date and time.';

  @override
  String get giftSaveDraft => 'Save draft';

  @override
  String get giftSeal => 'Seal capsule';

  @override
  String get giftDraftSaved => 'Draft saved';

  @override
  String get giftSealedSuccess => 'Capsule sealed';

  @override
  String get giftDraft => 'Draft';

  @override
  String get giftSealed => 'Sealed';

  @override
  String get giftCancelled => 'Cancelled';

  @override
  String get giftEmpty => 'No gift capsules yet';

  @override
  String get giftViewList => 'View capsules';

  @override
  String get giftEditDraft => 'Edit draft';

  @override
  String get giftTitleRequired => 'Enter a capsule title';

  @override
  String get giftMessageRequired => 'Enter a secret message';

  @override
  String get giftTitleTooLong => 'Title must be 120 characters or less';

  @override
  String get giftMessageTooLong => 'Message must be 20,000 characters or less';

  @override
  String get giftDateRequired => 'Choose an opening date and time';

  @override
  String get giftDateInvalid => 'Choose a future date and time';

  @override
  String get giftNotAuthenticated => 'Sign in to create a gift capsule';

  @override
  String get giftPermissionDenied =>
      'You do not have access to this capsule, or it can no longer be edited.';

  @override
  String get giftOffline =>
      'No connection. Connect to the internet and try again.';

  @override
  String get giftSaveError => 'Could not save the capsule. Please try again.';

  @override
  String get giftDetails => 'Capsule details';

  @override
  String get giftOpenOn => 'Opens on';

  @override
  String get giftNoSharingYet => 'Choose a recipient to send this capsule.';

  @override
  String get giftInvitationExpired => 'This invitation has expired.';

  @override
  String get giftInvitationRevoked => 'This invitation was revoked.';

  @override
  String get giftCapsuleLocked => 'This capsule is still locked.';

  @override
  String get memoryDropId => 'Memory Drop ID';

  @override
  String get createMemoryDropId => 'Create ID';

  @override
  String get yourUniqueId => 'Your unique ID';

  @override
  String get idAlreadyTaken => 'This ID is already taken';

  @override
  String get idAvailable => 'ID may be available';

  @override
  String get findUser => 'Find a person';

  @override
  String get whoToSendMemory => 'Who would you like to send this memory to?';

  @override
  String get enterMemoryDropId => 'Enter a Memory Drop ID';

  @override
  String get userNotFound => 'No person found with this ID';

  @override
  String get selectRecipient => 'Select';

  @override
  String get recipientSelected => 'Recipient selected';

  @override
  String get copyId => 'Copy';

  @override
  String get copiedId => 'Copied';

  @override
  String get retryAction => 'Retry';

  @override
  String get noConnection => 'No connection';

  @override
  String get idSetupDescription =>
      'Create a unique ID so friends can find you and send memories.';

  @override
  String get idPublicNotice =>
      'Your ID is visible to other Memory Drop users in exact search.';

  @override
  String get idFormatHint =>
      '3–20 characters. Start with a letter; use a–z, 0–9 and _.';

  @override
  String get publicNameOptional => 'Public name (optional)';

  @override
  String get idInvalid =>
      'Use 3–20 lowercase letters, digits or _, starting with a letter.';

  @override
  String get idReserved => 'This ID is unavailable';

  @override
  String get idCreateFailed => 'Could not create ID. Please try again.';

  @override
  String get idCreated => 'Memory Drop ID created';

  @override
  String get selectedNotSent =>
      'Selected for this capsule. The invitation has not been sent yet.';

  @override
  String get chooseRecipient => 'Choose recipient';

  @override
  String get giftSendMemory => 'Send memory';

  @override
  String get giftSend => 'Send';

  @override
  String get giftCancelAction => 'Cancel';

  @override
  String get giftSendConfirmTitle => 'Send capsule?';

  @override
  String giftSendConfirm(String recipient) {
    return 'Send this capsule to $recipient?';
  }

  @override
  String get giftSentSuccess => 'Invitation sent';

  @override
  String get giftAlreadySent => 'An invitation already exists for this person';

  @override
  String get giftCheckingInvitation => 'Checking invitation…';

  @override
  String get giftReceived => 'Received';

  @override
  String get giftSent => 'Sent';

  @override
  String get giftInboxEmpty => 'Memories shared with you will appear here';

  @override
  String get giftSentEmpty => 'Invitations you send will appear here';

  @override
  String get giftFrom => 'From';

  @override
  String get giftTo => 'To';

  @override
  String get giftSenderFallback => 'Memory Drop user';

  @override
  String get giftInvitationTitle => 'Someone sent you a memory';

  @override
  String get giftPending => 'Waiting for acceptance';

  @override
  String get giftAccepted => 'Accepted';

  @override
  String get giftDeclined => 'Declined';

  @override
  String get giftRevoked => 'Revoked';

  @override
  String get giftAccept => 'Accept';

  @override
  String get giftDecline => 'Decline';

  @override
  String get giftRevoke => 'Revoke invitation';

  @override
  String get giftRevokeConfirm => 'Revoke this invitation?';

  @override
  String get giftAcceptedSuccess => 'Memory added to Received';

  @override
  String get giftDeclinedSuccess => 'Invitation declined';

  @override
  String get giftRevokedSuccess => 'Invitation revoked';

  @override
  String get giftLockedUntilDate => 'Locked until the opening date';

  @override
  String get giftCanOpen => 'Ready to open';

  @override
  String get giftOpenMemory => 'Open memory';

  @override
  String get giftWaitingMoment => 'This memory is waiting for its moment.';

  @override
  String get giftTimeHasCome => 'The moment is here!';

  @override
  String get giftCheckingAccess => 'Checking access…';

  @override
  String get giftMemoryOpened => 'Memory opened';

  @override
  String get giftReturnReceived => 'Back to Received';

  @override
  String get giftCreatedOn => 'Created';

  @override
  String get giftOfflineOpening =>
      'Connect to the internet to open this memory.';

  @override
  String get giftInvitationMissing => 'This invitation is no longer available.';

  @override
  String giftCountdownDaysHours(int days, int hours) {
    return 'Opens in $days d $hours h';
  }

  @override
  String giftCountdownHoursMinutes(int hours, int minutes) {
    return 'Opens in $hours h $minutes min';
  }

  @override
  String giftCountdownMinutesSeconds(int minutes, int seconds) {
    return 'Opens in $minutes min $seconds sec';
  }

  @override
  String get giftOpeningCondition => 'Opens on the selected date';

  @override
  String get giftInvitationStatus => 'Invitation status';

  @override
  String get giftShareCapsule => 'Share capsule';

  @override
  String get giftShareTitle => 'Share a memory';

  @override
  String get giftShareDescription =>
      'Send an invitation to the person you created this capsule for.';

  @override
  String get giftViaAccount => 'With Memory Drop ID';

  @override
  String get giftViaLinkCode => 'With a link or code';

  @override
  String get giftCreateInvitation => 'Create invitation';

  @override
  String get giftCopyCode => 'Copy code';

  @override
  String get giftCopyLink => 'Copy link';

  @override
  String get giftShareLinkAction => 'Share link';

  @override
  String get giftShareAction => 'Share';

  @override
  String get giftClaimMemory => 'Receive a memory';

  @override
  String get giftPasteCode => 'Paste invitation code';

  @override
  String get giftContinue => 'Continue';

  @override
  String get giftPaste => 'Paste';

  @override
  String get giftClear => 'Clear';

  @override
  String get giftReceiveCapsule => 'Receive capsule';

  @override
  String get giftClaimConfirm => 'Receive and accept this capsule?';

  @override
  String get giftLinkNotice =>
      'Anyone with this unaddressed code can claim the invitation first. Share it only with the intended person.';

  @override
  String get giftLinkUnavailable =>
      'HTTPS links are not configured yet. Share the code and ask the recipient to paste it into Memory Drop.';

  @override
  String get giftCopied => 'Copied';

  @override
  String get giftCodeInvalid => 'This invitation is invalid.';

  @override
  String get giftAlreadyClaimed => 'This invitation has already been used.';

  @override
  String get giftLinkChannel => 'Via code';

  @override
  String get giftRevokeLink => 'Revoke link';

  @override
  String get giftShareInstructions =>
      'Open Memory Drop ? My Drops ? Receive a memory, then paste this code:';

  @override
  String get giftTokenExpires => 'Code expires';

  @override
  String get giftClaimedSuccess => 'Memory added to Received';

  @override
  String get giftPreview => 'Invitation preview';

  @override
  String get giftClaimManualHint => 'Paste the full 32-character code.';

  @override
  String get giftShareFailed =>
      'Could not open the share sheet. Copy the code instead.';

  @override
  String get giftAwaitingClaim => 'Awaiting recipient';
}
