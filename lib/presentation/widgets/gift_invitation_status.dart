import 'package:flutter/material.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../l10n/app_localizations.dart';

String giftInvitationStatusLabel(
  GiftInvitationStatus status,
  AppLocalizations strings,
) => switch (status) {
  GiftInvitationStatus.pending => strings.giftPending,
  GiftInvitationStatus.accepted => strings.giftAccepted,
  GiftInvitationStatus.declined => strings.giftDeclined,
  GiftInvitationStatus.revoked => strings.giftRevoked,
  _ => strings.giftSaveError,
};

IconData giftInvitationStatusIcon(GiftInvitationStatus status) =>
    switch (status) {
      GiftInvitationStatus.pending => Icons.hourglass_top_rounded,
      GiftInvitationStatus.accepted => Icons.check_circle_outline_rounded,
      GiftInvitationStatus.declined => Icons.cancel_outlined,
      GiftInvitationStatus.revoked => Icons.block_rounded,
      _ => Icons.help_outline_rounded,
    };
