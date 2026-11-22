import '../../domain/entities/gift_failure.dart';
import '../../l10n/app_localizations.dart';

String giftFailureText(Object failure, AppLocalizations strings) =>
    switch (failure) {
      NotAuthenticated() => strings.giftNotAuthenticated,
      NetworkUnavailable() => strings.giftOffline,
      PermissionDenied() || AlreadyAccepted() => strings.giftPermissionDenied,
      AlreadySent() => strings.giftAlreadySent,
      InvitationExpired() => strings.giftInvitationExpired,
      InvitationRevoked() => strings.giftInvitationRevoked,
      CapsuleLocked() => strings.giftCapsuleLocked,
      _ => strings.giftSaveError,
    };
