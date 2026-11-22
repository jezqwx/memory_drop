import '../entities/gift_capsule.dart';
import '../entities/gift_inbox_item.dart';

abstract class GiftCapsuleRepository {
  Future<GiftCapsule> createDraft({
    required String previewTitle,
    required DateTime unlockAt,
  });

  /// Creates metadata and private text together, avoiding an empty draft.
  Future<GiftCapsule> createDraftWithContent({
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  });

  Future<GiftCapsule> updateDraftWithContent({
    required String capsuleId,
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  });

  Future<GiftCapsuleContent> saveContent({
    required String capsuleId,
    required String message,
  });

  Future<GiftCapsule> sealCapsule(String capsuleId);
  Future<List<GiftCapsule>> getOwnCapsules();
  Future<List<GiftInvitation>> getSentInvitations();
  Future<List<GiftInboxItem>> getIncomingInvitations();
  Future<GiftCapsule> getCapsule(String capsuleId);
  Future<GiftCapsuleContent> getContent(String capsuleId);

  /// Server-only authorization probe. Dart discards the payload, although the
  /// Firestore Android SDK can retain a copy in its persistent cache.
  Future<void> checkContentAccess(String capsuleId);

  Future<GiftInvitation> sendToAccount({
    required String capsuleId,
    required String recipientUid,
  });

  Future<void> acceptInvitation({
    required String capsuleId,
    required String invitationId,
  });

  Future<void> declineInvitation({
    required String capsuleId,
    required String invitationId,
  });

  Future<void> revokeInvitation({
    required String capsuleId,
    required String invitationId,
  });

  Future<PublicProfile> createPublicProfile({
    required String handle,
    required String displayName,
  });

  Future<PublicProfile?> findUserByHandle(String handle);

  Future<PublicProfile?> getOwnPublicProfile();
  Future<PublicProfile?> getPublicProfile(String uid);
  Future<GiftInvitation> getInvitation(String capsuleId, String invitationId);
  Future<bool> isHandleAvailable(String handle);

  Future<CreatedGiftToken> createOneTimeInvitation({
    required String capsuleId,
    Duration validity = const Duration(days: 7),
  });

  Future<GiftInvitation> claimToken(String token);

  /// Safe metadata for a bearer token; never includes the sealed message.
  Future<InviteToken> getTokenPreview(String token);
}
