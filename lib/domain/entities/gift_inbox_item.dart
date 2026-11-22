import 'gift_capsule.dart';

class GiftInboxItem {
  const GiftInboxItem({
    required this.invitation,
    required this.previewTitle,
    required this.receivedAt,
  });

  final GiftInvitation invitation;
  final String previewTitle;
  final DateTime receivedAt;
}

class CreatedGiftToken {
  const CreatedGiftToken({
    required this.token,
    required this.capsuleId,
    required this.invitationId,
    required this.expiresAt,
  });

  /// A bearer secret. Share only with the intended recipient.
  final String token;
  final String capsuleId;
  final String invitationId;
  final DateTime expiresAt;
}
