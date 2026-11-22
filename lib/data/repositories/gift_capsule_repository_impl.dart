import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../../domain/entities/gift_inbox_item.dart';
import '../../domain/repositories/gift_capsule_repository.dart';
import '../datasources/gift_capsule_firestore_data_source.dart';
import '../datasources/gift_identity_firestore_data_source.dart';
import '../datasources/gift_invitation_firestore_data_source.dart';
import '../datasources/gift_token_firestore_data_source.dart';

class GiftCapsuleRepositoryImpl implements GiftCapsuleRepository {
  const GiftCapsuleRepositoryImpl({
    required this.auth,
    required this.capsules,
    required this.invitations,
    required this.identity,
    required this.tokens,
  });

  final FirebaseAuth auth;
  final GiftCapsuleFirestoreDataSource capsules;
  final GiftInvitationFirestoreDataSource invitations;
  final GiftIdentityFirestoreDataSource identity;
  final GiftTokenFirestoreDataSource tokens;

  String get _uid => auth.currentUser?.uid ?? (throw const NotAuthenticated());

  Future<T> _guard<T>(Future<T> Function(String uid) action) async {
    final uid = _uid;
    try {
      final result = await action(uid);
      if (auth.currentUser?.uid != uid) throw const NotAuthenticated();
      return result;
    } on GiftFailure {
      rethrow;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') throw const PermissionDenied();
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        throw const NetworkUnavailable();
      }
      if (error.code == 'not-found') throw const InvitationNotFound();
      if (error.code == 'already-exists') throw const AlreadyClaimed();
      throw const UnknownFailure();
    } on FormatException {
      throw const UnknownFailure();
    }
  }

  Future<GiftCapsule> _ownCapsule(String uid, String capsuleId) async {
    final capsule = await capsules.getCapsule(capsuleId);
    if (capsule.ownerUid != uid) throw const PermissionDenied();
    return capsule;
  }

  @override
  Future<GiftCapsule> createDraft({
    required String previewTitle,
    required DateTime unlockAt,
  }) => _guard(
    (uid) => capsules.createDraft(
      ownerUid: uid,
      previewTitle: previewTitle,
      unlockAt: unlockAt,
    ),
  );

  @override
  Future<GiftCapsule> createDraftWithContent({
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  }) => _guard(
    (uid) => capsules.createDraftWithContent(
      ownerUid: uid,
      previewTitle: previewTitle,
      message: message,
      unlockAt: unlockAt,
    ),
  );

  @override
  Future<GiftCapsule> updateDraftWithContent({
    required String capsuleId,
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  }) => _guard(
    (uid) => capsules.updateDraftWithContent(
      capsuleId: capsuleId,
      ownerUid: uid,
      previewTitle: previewTitle,
      message: message,
      unlockAt: unlockAt,
    ),
  );

  @override
  Future<GiftCapsuleContent> saveContent({
    required String capsuleId,
    required String message,
  }) => _guard((uid) async {
    await _ownCapsule(uid, capsuleId);
    return capsules.saveContent(capsuleId: capsuleId, message: message);
  });

  @override
  Future<GiftCapsule> sealCapsule(String capsuleId) => _guard((uid) async {
    await _ownCapsule(uid, capsuleId);
    return capsules.sealCapsule(capsuleId);
  });

  @override
  Future<List<GiftCapsule>> getOwnCapsules() =>
      _guard((uid) => capsules.getOwnCapsules(uid));

  @override
  Future<List<GiftInvitation>> getSentInvitations() => _guard(
    (uid) async => invitations.getSent(await capsules.getOwnCapsules(uid)),
  );

  @override
  Future<List<GiftInboxItem>> getIncomingInvitations() =>
      _guard((uid) => invitations.getIncoming(uid));

  @override
  Future<GiftCapsule> getCapsule(String capsuleId) =>
      _guard((_) => capsules.getCapsule(capsuleId));

  @override
  Future<GiftCapsuleContent> getContent(String capsuleId) => _guard((_) async {
    try {
      return await capsules.getContent(capsuleId);
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      // Metadata is server-read and only an active grantee can see it.
      // This timestamp is a UI hint; Rules still decide actual access.
      try {
        final capsule = await capsules.getCapsule(capsuleId);
        if (capsule.lifecycle == CapsuleLifecycle.sealed &&
            capsule.conditionType == UnlockConditionType.date &&
            DateTime.now().toUtc().isBefore(capsule.unlockAt)) {
          throw const CapsuleLocked();
        }
      } on GiftFailure {
        rethrow;
      } on FirebaseException {
        // Keep the original denial when metadata is unavailable.
      }
      throw const PermissionDenied();
    }
  });

  @override
  Future<void> checkContentAccess(String capsuleId) async {
    await getContent(capsuleId);
  }

  @override
  Future<GiftInvitation> sendToAccount({
    required String capsuleId,
    required String recipientUid,
  }) => _guard(
    (uid) async => invitations.sendToAccount(
      capsule: await _ownCapsule(uid, capsuleId),
      recipientUid: recipientUid,
    ),
  );

  @override
  Future<void> acceptInvitation({
    required String capsuleId,
    required String invitationId,
  }) => _guard((uid) => invitations.accept(capsuleId, invitationId, uid));

  @override
  Future<void> declineInvitation({
    required String capsuleId,
    required String invitationId,
  }) => _guard((uid) => invitations.decline(capsuleId, invitationId, uid));

  @override
  Future<void> revokeInvitation({
    required String capsuleId,
    required String invitationId,
  }) => _guard((uid) => invitations.revoke(capsuleId, invitationId, uid));

  @override
  Future<PublicProfile> createPublicProfile({
    required String handle,
    required String displayName,
  }) => _guard(
    (uid) => identity.createProfile(
      uid: uid,
      handle: handle,
      displayName: displayName,
    ),
  );

  @override
  Future<PublicProfile?> findUserByHandle(String handle) =>
      _guard((_) => identity.findByHandle(handle));

  @override
  Future<PublicProfile?> getOwnPublicProfile() =>
      _guard((uid) => identity.getOwnProfile(uid));

  @override
  Future<PublicProfile?> getPublicProfile(String uid) =>
      _guard((_) => identity.getByUid(uid));

  @override
  Future<GiftInvitation> getInvitation(String capsuleId, String invitationId) =>
      _guard((_) => invitations.getInvitation(capsuleId, invitationId));

  @override
  Future<bool> isHandleAvailable(String handle) =>
      _guard((_) => identity.isAvailable(handle));

  @override
  Future<CreatedGiftToken> createOneTimeInvitation({
    required String capsuleId,
    Duration validity = const Duration(days: 7),
  }) => _guard(
    (uid) async => tokens.create(
      capsule: await _ownCapsule(uid, capsuleId),
      validity: validity,
    ),
  );

  @override
  Future<GiftInvitation> claimToken(String token) =>
      _guard((uid) => tokens.claim(token, uid));

  @override
  Future<InviteToken> getTokenPreview(String token) =>
      _guard((uid) => tokens.preview(token, uid));
}
