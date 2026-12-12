import 'dart:async';

import 'package:memory_drop/domain/entities/gift_capsule.dart';
import 'package:memory_drop/domain/entities/gift_failure.dart';
import 'package:memory_drop/domain/entities/gift_inbox_item.dart';
import 'package:memory_drop/domain/repositories/gift_capsule_repository.dart';

class FakeGiftCapsuleRepository implements GiftCapsuleRepository {
  final Map<String, PublicProfile> profiles = {};
  String currentUid = 'user-a';
  int profileCreateCalls = 0;

  @override
  Future<PublicProfile?> getOwnPublicProfile() async =>
      profiles.values.where((profile) => profile.uid == currentUid).firstOrNull;

  @override
  Future<bool> isHandleAvailable(String handle) async =>
      !profiles.containsKey(handle);

  @override
  Future<PublicProfile?> findUserByHandle(String handle) async =>
      profiles[handle];

  @override
  Future<PublicProfile?> getPublicProfile(String uid) async =>
      profiles.values.where((profile) => profile.uid == uid).firstOrNull;

  final invitations = <String, GiftInvitation>{};
  final photoPaths = <String, String?>{};

  String _invitationKey(String capsuleId, String recipientUid) =>
      '$capsuleId/$recipientUid';

  String _keyForId(String capsuleId, String invitationId) {
    for (final entry in invitations.entries) {
      if (entry.value.capsuleId == capsuleId &&
          entry.value.id == invitationId) {
        return entry.key;
      }
    }
    final prefix = '${capsuleId}_';
    if (!invitationId.startsWith(prefix)) throw const PermissionDenied();
    return _invitationKey(capsuleId, invitationId.substring(prefix.length));
  }

  @override
  Future<GiftInvitation> sendToAccount({
    required String capsuleId,
    required String recipientUid,
  }) async {
    final capsule = capsules[capsuleId]!;
    if (capsule.lifecycle != CapsuleLifecycle.sealed ||
        capsule.ownerUid != currentUid ||
        recipientUid == currentUid) {
      throw const PermissionDenied();
    }
    final key = _invitationKey(capsuleId, recipientUid);
    if (invitations.containsKey(key)) throw const AlreadySent();
    final invitation = GiftInvitation(
      id: '${capsuleId}_$recipientUid',
      capsuleId: capsuleId,
      ownerUid: currentUid,
      recipientUid: recipientUid,
      channel: GiftInvitationChannel.account,
      status: GiftInvitationStatus.pending,
      createdAt: DateTime.now().toUtc(),
    );
    invitations[key] = invitation;
    return invitation;
  }

  GiftInvitation _copyStatus(GiftInvitation old, GiftInvitationStatus status) =>
      GiftInvitation(
        id: old.id,
        capsuleId: old.capsuleId,
        ownerUid: old.ownerUid,
        recipientUid: old.recipientUid,
        channel: old.channel,
        tokenId: old.tokenId,
        status: status,
        createdAt: old.createdAt,
        acceptedAt: status == GiftInvitationStatus.accepted
            ? DateTime.now().toUtc()
            : old.acceptedAt,
        declinedAt: status == GiftInvitationStatus.declined
            ? DateTime.now().toUtc()
            : old.declinedAt,
        revokedAt: status == GiftInvitationStatus.revoked
            ? DateTime.now().toUtc()
            : old.revokedAt,
      );

  final tokens = <String, InviteToken>{};
  int tokenCreateCalls = 0;
  GiftFailure? tokenPreviewFailure;

  @override
  Future<CreatedGiftToken> createOneTimeInvitation({
    required String capsuleId,
    Duration validity = const Duration(days: 7),
  }) async {
    final capsule = capsules[capsuleId]!;
    if (capsule.ownerUid != currentUid ||
        capsule.lifecycle != CapsuleLifecycle.sealed) {
      throw const PermissionDenied();
    }
    tokenCreateCalls++;
    final token = tokenCreateCalls.toString().padLeft(32, 'A');
    final inviteId = 'link-$tokenCreateCalls';
    final now = DateTime.now().toUtc();
    final expires = now.add(validity);
    tokens[token] = InviteToken(
      id: token,
      capsuleId: capsuleId,
      invitationId: inviteId,
      ownerUid: currentUid,
      previewTitle: capsule.previewTitle,
      state: InviteTokenState.unused,
      createdAt: now,
      expiresAt: expires,
    );
    invitations['$capsuleId/$inviteId'] = GiftInvitation(
      id: inviteId,
      capsuleId: capsuleId,
      ownerUid: currentUid,
      channel: GiftInvitationChannel.link,
      status: GiftInvitationStatus.pending,
      tokenId: token,
      createdAt: now,
    );
    return CreatedGiftToken(
      token: token,
      capsuleId: capsuleId,
      invitationId: inviteId,
      expiresAt: expires,
    );
  }

  @override
  Future<InviteToken> getTokenPreview(String token) async {
    if (tokenPreviewFailure case final failure?) throw failure;
    final item = tokens[token];
    if (item == null) throw const InvitationNotFound();
    if (item.ownerUid == currentUid) throw const PermissionDenied();
    if (item.state == InviteTokenState.revoked) {
      throw const InvitationRevoked();
    }
    if (item.state == InviteTokenState.claimed) throw const AlreadyClaimed();
    if (!item.expiresAt.isAfter(DateTime.now().toUtc())) {
      throw const InvitationExpired();
    }
    return item;
  }

  @override
  Future<GiftInvitation> claimToken(String token) async {
    final item = await getTokenPreview(token);
    tokens[token] = InviteToken(
      id: item.id,
      capsuleId: item.capsuleId,
      invitationId: item.invitationId,
      ownerUid: item.ownerUid,
      previewTitle: item.previewTitle,
      state: InviteTokenState.claimed,
      createdAt: item.createdAt,
      expiresAt: item.expiresAt,
      claimedByUid: currentUid,
      claimedAt: DateTime.now().toUtc(),
    );
    final key = _keyForId(item.capsuleId, item.invitationId);
    final old = invitations[key]!;
    final claimed = GiftInvitation(
      id: old.id,
      capsuleId: old.capsuleId,
      ownerUid: old.ownerUid,
      recipientUid: currentUid,
      channel: old.channel,
      status: old.status,
      tokenId: old.tokenId,
      createdAt: old.createdAt,
    );
    invitations[key] = claimed;
    return claimed;
  }

  @override
  Future<void> acceptInvitation({
    required String capsuleId,
    required String invitationId,
  }) async {
    final key = _keyForId(capsuleId, invitationId);
    final old = invitations[key]!;
    if (old.recipientUid != currentUid ||
        old.status != GiftInvitationStatus.pending) {
      throw const PermissionDenied();
    }
    invitations[key] = _copyStatus(old, GiftInvitationStatus.accepted);
  }

  @override
  Future<void> declineInvitation({
    required String capsuleId,
    required String invitationId,
  }) async {
    final key = _keyForId(capsuleId, invitationId);
    final old = invitations[key]!;
    if (old.recipientUid != currentUid ||
        old.status != GiftInvitationStatus.pending) {
      throw const PermissionDenied();
    }
    invitations[key] = _copyStatus(old, GiftInvitationStatus.declined);
  }

  @override
  Future<void> revokeInvitation({
    required String capsuleId,
    required String invitationId,
  }) async {
    final key = _keyForId(capsuleId, invitationId);
    final old = invitations[key]!;
    if (old.ownerUid != currentUid ||
        old.status == GiftInvitationStatus.revoked) {
      throw const PermissionDenied();
    }
    invitations[key] = _copyStatus(old, GiftInvitationStatus.revoked);
    if (old.tokenId != null) {
      final token = tokens[old.tokenId];
      if (token != null && token.state == InviteTokenState.unused) {
        tokens[old.tokenId!] = InviteToken(
          id: token.id,
          capsuleId: token.capsuleId,
          invitationId: token.invitationId,
          ownerUid: token.ownerUid,
          previewTitle: token.previewTitle,
          state: InviteTokenState.revoked,
          createdAt: token.createdAt,
          expiresAt: token.expiresAt,
        );
      }
    }
  }

  @override
  Future<GiftInvitation> getInvitation(
    String capsuleId,
    String invitationId,
  ) async => invitations[_keyForId(capsuleId, invitationId)]!;

  @override
  Future<List<GiftInvitation>> getSentInvitations() async =>
      invitations.values.where((item) => item.ownerUid == currentUid).toList();

  @override
  Future<List<GiftInboxItem>> getIncomingInvitations() async => invitations
      .values
      .where((item) => item.recipientUid == currentUid)
      .map(
        (item) => GiftInboxItem(
          invitation: item,
          previewTitle: capsules[item.capsuleId]!.previewTitle,
          receivedAt: item.createdAt,
        ),
      )
      .toList();

  @override
  Future<PublicProfile> createPublicProfile({
    required String handle,
    required String displayName,
  }) async {
    profileCreateCalls++;
    if (profiles.containsKey(handle)) throw const HandleAlreadyTaken();
    final profile = PublicProfile(
      uid: currentUid,
      handle: handle,
      displayName: displayName,
      createdAt: DateTime.now().toUtc(),
    );
    profiles[handle] = profile;
    return profile;
  }

  final capsules = <String, GiftCapsule>{};
  final messages = <String, String>{};
  int accessChecks = 0;
  GiftFailure? accessFailure;
  bool? accessAllowed;
  Completer<void>? accessGate;
  int contentReads = 0;

  @override
  Future<void> checkContentAccess(String capsuleId) async {
    accessChecks++;
    if (accessGate case final gate?) await gate.future;
    if (accessFailure case final failure?) throw failure;
    final capsule = capsules[capsuleId]!;
    if (capsule.ownerUid == currentUid) return;
    final invited = invitations.values.any(
      (item) =>
          item.capsuleId == capsuleId &&
          item.recipientUid == currentUid &&
          item.status == GiftInvitationStatus.accepted,
    );
    if (!invited || capsule.lifecycle != CapsuleLifecycle.sealed) {
      throw const PermissionDenied();
    }
    if (!(accessAllowed ??
        !DateTime.now().toUtc().isBefore(capsule.unlockAt))) {
      throw const CapsuleLocked();
    }
  }

  GiftFailure? createFailure;
  Completer<void>? createGate;
  int createCalls = 0;
  int sealCalls = 0;

  @override
  Future<GiftCapsule> createDraftWithContent({
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  }) async {
    createCalls++;
    if (createGate != null) await createGate!.future;
    if (createFailure != null) throw createFailure!;
    final id = 'gift-$createCalls';
    final capsule = GiftCapsule(
      id: id,
      ownerUid: 'user-a',
      previewTitle: previewTitle,
      lifecycle: CapsuleLifecycle.draft,
      conditionType: UnlockConditionType.date,
      unlockAt: unlockAt,
      createdAt: DateTime.now().toUtc(),
    );
    capsules[id] = capsule;
    messages[id] = message;
    return capsule;
  }

  @override
  Future<GiftCapsule> updateDraftWithContent({
    required String capsuleId,
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  }) async {
    final old = capsules[capsuleId]!;
    if (old.lifecycle != CapsuleLifecycle.draft) throw const PermissionDenied();
    final updated = GiftCapsule(
      id: capsuleId,
      ownerUid: old.ownerUid,
      previewTitle: previewTitle,
      lifecycle: old.lifecycle,
      conditionType: old.conditionType,
      unlockAt: unlockAt,
      createdAt: old.createdAt,
    );
    capsules[capsuleId] = updated;
    messages[capsuleId] = message;
    return updated;
  }

  @override
  Future<GiftCapsule> sealCapsule(String capsuleId) async {
    sealCalls++;
    final old = capsules[capsuleId]!;
    if (old.lifecycle != CapsuleLifecycle.draft) throw const PermissionDenied();
    final sealed = GiftCapsule(
      id: old.id,
      ownerUid: old.ownerUid,
      previewTitle: old.previewTitle,
      lifecycle: CapsuleLifecycle.sealed,
      conditionType: old.conditionType,
      unlockAt: old.unlockAt,
      createdAt: old.createdAt,
      sealedAt: DateTime.now().toUtc(),
    );
    capsules[capsuleId] = sealed;
    return sealed;
  }

  @override
  Future<List<GiftCapsule>> getOwnCapsules() async => capsules.values.toList();

  @override
  Future<GiftCapsule> getCapsule(String capsuleId) async =>
      capsules[capsuleId]!;

  @override
  Future<GiftCapsuleContent> getContent(String capsuleId) async {
    contentReads++;
    await checkContentAccess(capsuleId);
    return GiftCapsuleContent(
      capsuleId: capsuleId,
      message: messages[capsuleId]!,
      createdAt: DateTime.now().toUtc(),
      photoPath: photoPaths[capsuleId],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
