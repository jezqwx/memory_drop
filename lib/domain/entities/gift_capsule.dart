/// Machine-readable states. UI labels belong in ARB files, not Firestore.
enum CapsuleLifecycle { unknown, draft, sealed, cancelled }

enum UnlockConditionType { unknown, date, location }

enum GiftInvitationStatus { unknown, pending, accepted, declined, revoked }

enum GiftInvitationChannel { unknown, account, link }

enum InviteTokenState { unknown, unused, claimed, expired, revoked }

/// Opening is derived from server time; it is never a writable document state.
enum CapsuleOpeningState { unavailable, locked, unlocked }

class GiftCapsule {
  const GiftCapsule({
    required this.id,
    required this.ownerUid,
    required this.previewTitle,
    required this.lifecycle,
    required this.conditionType,
    required this.unlockAt,
    required this.createdAt,
    this.sealedAt,
    this.cancelledAt,
    this.schemaVersion = 1,
  });

  final String id;
  final String ownerUid;
  final String previewTitle;
  final CapsuleLifecycle lifecycle;
  final UnlockConditionType conditionType;
  final DateTime unlockAt;
  final DateTime createdAt;
  final DateTime? sealedAt;
  final DateTime? cancelledAt;
  final int schemaVersion;

  CapsuleOpeningState openingAt(DateTime serverTime) {
    if (lifecycle != CapsuleLifecycle.sealed ||
        conditionType != UnlockConditionType.date) {
      return CapsuleOpeningState.unavailable;
    }
    return serverTime.isBefore(unlockAt)
        ? CapsuleOpeningState.locked
        : CapsuleOpeningState.unlocked;
  }
}

/// Stored separately from capsule metadata. Never put this text in an inbox.
class GiftCapsuleContent {
  const GiftCapsuleContent({
    required this.capsuleId,
    required this.message,
    required this.createdAt,
    this.photoPath,
    this.schemaVersion = 1,
  });

  final String capsuleId;
  final String message;
  final DateTime createdAt;
  final String? photoPath;
  final int schemaVersion;
}

class GiftInvitation {
  const GiftInvitation({
    required this.id,
    required this.capsuleId,
    required this.ownerUid,
    required this.channel,
    required this.status,
    required this.createdAt,
    this.recipientUid,
    this.tokenId,
    this.acceptedAt,
    this.declinedAt,
    this.revokedAt,
    this.schemaVersion = 1,
  });

  final String id;
  final String capsuleId;
  final String ownerUid;
  final String? recipientUid;
  final GiftInvitationChannel channel;
  final GiftInvitationStatus status;
  final String? tokenId;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? declinedAt;
  final DateTime? revokedAt;
  final int schemaVersion;
}

class RecipientGrant {
  const RecipientGrant({
    required this.capsuleId,
    required this.ownerUid,
    required this.recipientUid,
    required this.invitationId,
    required this.active,
    required this.acceptedAt,
    this.revokedAt,
    this.schemaVersion = 1,
  });

  final String capsuleId;
  final String ownerUid;
  final String recipientUid;
  final String invitationId;
  final bool active;
  final DateTime acceptedAt;
  final DateTime? revokedAt;
  final int schemaVersion;
}

/// The opaque ID itself is a bearer secret. Only exact document reads are allowed.
class InviteToken {
  const InviteToken({
    required this.id,
    required this.capsuleId,
    required this.invitationId,
    required this.ownerUid,
    required this.previewTitle,
    required this.state,
    required this.createdAt,
    required this.expiresAt,
    this.claimedByUid,
    this.claimedAt,
    this.schemaVersion = 1,
  });

  final String id;
  final String capsuleId;
  final String invitationId;
  final String ownerUid;
  final String previewTitle;
  final InviteTokenState state;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? claimedByUid;
  final DateTime? claimedAt;
  final int schemaVersion;

  bool isClaimableAt(DateTime serverTime) =>
      state == InviteTokenState.unused && serverTime.isBefore(expiresAt);
}

/// A public handle is an address, not an invitation secret.
class PublicProfile {
  const PublicProfile({
    required this.uid,
    required this.handle,
    required this.displayName,
    required this.createdAt,
    this.photoUrl,
    this.schemaVersion = 1,
  });

  final String uid;
  final String handle;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final int schemaVersion;
}
