import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/app_localizations.dart';

String authErrorMessage(AppLocalizations strings, Object error) {
  if (error is! FirebaseAuthException) return strings.authUnknownError;

  switch (error.code) {
    case 'invalid-email':
      return strings.authInvalidEmail;
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return strings.authInvalidCredential;
    case 'email-already-in-use':
      return strings.authEmailAlreadyInUse;
    case 'weak-password':
      return strings.authWeakPassword;
    case 'network-request-failed':
      return strings.authNetworkError;
    case 'too-many-requests':
      return strings.authTooManyRequests;
    default:
      return strings.authUnknownError;
  }
}
