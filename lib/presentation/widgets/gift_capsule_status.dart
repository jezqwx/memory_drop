import 'package:flutter/material.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../l10n/app_localizations.dart';

String giftCapsuleStatusLabel(
  CapsuleLifecycle lifecycle,
  AppLocalizations strings,
) => switch (lifecycle) {
  CapsuleLifecycle.draft => strings.giftDraft,
  CapsuleLifecycle.sealed => strings.giftSealed,
  CapsuleLifecycle.cancelled => strings.giftCancelled,
  CapsuleLifecycle.unknown => strings.loadError,
};

IconData giftCapsuleStatusIcon(CapsuleLifecycle lifecycle) =>
    switch (lifecycle) {
      CapsuleLifecycle.draft => Icons.edit_note_rounded,
      CapsuleLifecycle.sealed => Icons.lock_outline_rounded,
      CapsuleLifecycle.cancelled => Icons.block_outlined,
      CapsuleLifecycle.unknown => Icons.help_outline_rounded,
    };
