import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../../domain/entities/gift_inbox_item.dart';
import '../models/gift_firestore_models.dart';
import 'gift_firestore_paths.dart';

class GiftInvitationFirestoreDataSource {
  const GiftInvitationFirestoreDataSource(this.paths);

  final GiftFirestorePaths paths;

  Future<GiftInvitation> sendToAccount({
    required GiftCapsule capsule,
    required String recipientUid,
  }) async {
    if (capsule.lifecycle != CapsuleLifecycle.sealed ||
        capsule.ownerUid == recipientUid) {
      throw const PermissionDenied();
    }
    final ref = paths.invitation(capsule.id, '${capsule.id}_$recipientUid');
    final inboxRef = paths.inbox(recipientUid).doc(ref.id);
    final status = await paths.firestore.runTransaction((tx) async {
      final existing = await tx.get(ref);
      final recipient = await tx.get(paths.profile(recipientUid));
      final current = await tx.get(paths.capsule(capsule.id));
      if (existing.exists) return false;
      if (!recipient.exists ||
          recipient.data()?['uid'] != recipientUid ||
          current.data()?['ownerUid'] != capsule.ownerUid ||
          current.data()?['lifecycle'] != 'sealed') {
        return null;
      }
      tx.set(ref, {
        'capsuleId': capsule.id,
        'ownerUid': capsule.ownerUid,
        'recipientUid': recipientUid,
        'channel': 'account',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'schemaVersion': 1,
      });
      tx.set(inboxRef, {
        'capsuleId': capsule.id,
        'ownerUid': capsule.ownerUid,
        'previewTitle': capsule.previewTitle,
        'channel': 'account',
        'createdAt': FieldValue.serverTimestamp(),
        'schemaVersion': 1,
      });
      return true;
    });
    if (status == false) {
      final existing = await _read(capsule.id, ref.id);
      if (existing.status == GiftInvitationStatus.revoked) {
        throw const InvitationRevoked();
      }
      if (existing.status == GiftInvitationStatus.declined) {
        throw const PermissionDenied();
      }
      throw const AlreadySent();
    }
    if (status == null) throw const PermissionDenied();
    return _read(capsule.id, ref.id);
  }

  Future<List<GiftInvitation>> getSent(List<GiftCapsule> capsules) async {
    final result = <GiftInvitation>[];
    for (final capsule in capsules) {
      final snapshot = await paths
          .invitations(capsule.id)
          .limit(50)
          .get(const GetOptions(source: Source.server));
      result.addAll(
        snapshot.docs.map(
          (doc) => GiftInvitationModel.fromFirestore(
            capsule.id,
            doc.id,
            doc.data(),
          ).entity,
        ),
      );
    }
    return result;
  }

  Future<List<GiftInboxItem>> getIncoming(String uid) async {
    final snapshot = await paths
        .inbox(uid)
        .limit(50)
        .get(const GetOptions(source: Source.server));
    final result = <GiftInboxItem>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final capsuleId = data['capsuleId'];
      final previewTitle = data['previewTitle'];
      final createdAt = data['createdAt'];
      if (capsuleId is! String ||
          previewTitle is! String ||
          createdAt is! Timestamp) {
        throw const UnknownFailure();
      }
      final invitation = await _read(capsuleId, doc.id);
      if (invitation.recipientUid != uid ||
          invitation.ownerUid != data['ownerUid'] ||
          invitation.channel.name != data['channel']) {
        throw const PermissionDenied();
      }
      result.add(
        GiftInboxItem(
          invitation: invitation,
          previewTitle: previewTitle,
          receivedAt: createdAt.toDate().toUtc(),
        ),
      );
    }
    return result;
  }

  Future<GiftInvitation> _read(String capsuleId, String id) async {
    final snapshot = await paths
        .invitation(capsuleId, id)
        .get(const GetOptions(source: Source.server));
    return GiftInvitationModel.fromFirestore(
      capsuleId,
      id,
      requiredData(snapshot),
    ).entity;
  }

  Future<GiftInvitation> getInvitation(String capsuleId, String id) =>
      _read(capsuleId, id);

  Future<void> accept(String capsuleId, String id, String uid) async {
    if ((await _read(capsuleId, id)).recipientUid != uid) {
      throw const PermissionDenied();
    }
    final ref = paths.invitation(capsuleId, id);
    final grantRef = paths.grant(capsuleId, uid);
    final status = await paths.firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final invitation = GiftInvitationModel.fromFirestore(
        capsuleId,
        id,
        requiredData(snap),
      ).entity;
      if (invitation.recipientUid != uid) return GiftInvitationStatus.unknown;
      if (invitation.status != GiftInvitationStatus.pending) {
        return invitation.status;
      }
      final existingGrant = await tx.get(grantRef);
      if (existingGrant.exists &&
          (existingGrant.data()?['active'] != false ||
              existingGrant.data()?['ownerUid'] != invitation.ownerUid ||
              existingGrant.data()?['recipientUid'] != uid)) {
        return GiftInvitationStatus.unknown;
      }
      tx.update(ref, {
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
      if (existingGrant.exists) {
        tx.update(grantRef, {
          'invitationId': id,
          'active': true,
          'acceptedAt': FieldValue.serverTimestamp(),
          'revokedAt': FieldValue.delete(),
        });
      } else {
        tx.set(grantRef, {
          'ownerUid': invitation.ownerUid,
          'recipientUid': uid,
          'invitationId': id,
          'active': true,
          'acceptedAt': FieldValue.serverTimestamp(),
          'schemaVersion': 1,
        });
      }
      return GiftInvitationStatus.pending;
    });
    if (status == GiftInvitationStatus.accepted) throw const AlreadyAccepted();
    if (status == GiftInvitationStatus.revoked) throw const InvitationRevoked();
    if (status != GiftInvitationStatus.pending) throw const PermissionDenied();
  }

  Future<void> decline(String capsuleId, String id, String uid) async {
    if ((await _read(capsuleId, id)).recipientUid != uid) {
      throw const PermissionDenied();
    }
    final ref = paths.invitation(capsuleId, id);
    final status = await paths.firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final invitation = GiftInvitationModel.fromFirestore(
        capsuleId,
        id,
        requiredData(snap),
      ).entity;
      if (invitation.recipientUid != uid) return GiftInvitationStatus.unknown;
      if (invitation.status != GiftInvitationStatus.pending) {
        return invitation.status;
      }
      tx.update(ref, {
        'status': 'declined',
        'declinedAt': FieldValue.serverTimestamp(),
      });
      return GiftInvitationStatus.pending;
    });
    if (status == GiftInvitationStatus.revoked) throw const InvitationRevoked();
    if (status != GiftInvitationStatus.pending) throw const PermissionDenied();
  }

  Future<void> revoke(String capsuleId, String id, String uid) async {
    if ((await _read(capsuleId, id)).ownerUid != uid) {
      throw const PermissionDenied();
    }
    final ref = paths.invitation(capsuleId, id);
    final status = await paths.firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final invitation = GiftInvitationModel.fromFirestore(
        capsuleId,
        id,
        requiredData(snap),
      ).entity;
      if (invitation.ownerUid != uid) return GiftInvitationStatus.unknown;
      if (invitation.status == GiftInvitationStatus.revoked) {
        return invitation.status;
      }
      if (invitation.status != GiftInvitationStatus.pending &&
          invitation.status != GiftInvitationStatus.accepted) {
        return invitation.status;
      }
      DocumentSnapshot<Map<String, dynamic>>? token;
      if (invitation.channel == GiftInvitationChannel.link &&
          invitation.tokenId != null) {
        token = await tx.get(paths.token(invitation.tokenId!));
      }
      if (invitation.status == GiftInvitationStatus.accepted) {
        await tx.get(paths.grant(capsuleId, invitation.recipientUid!));
      }
      tx.update(ref, {
        'status': 'revoked',
        'revokedAt': FieldValue.serverTimestamp(),
      });
      if (invitation.status == GiftInvitationStatus.accepted) {
        tx.update(paths.grant(capsuleId, invitation.recipientUid!), {
          'active': false,
          'revokedAt': FieldValue.serverTimestamp(),
        });
      }
      if (token?.data()?['state'] == 'unused') {
        tx.update(paths.token(invitation.tokenId!), {'state': 'revoked'});
      }
      return GiftInvitationStatus.pending;
    });
    if (status == GiftInvitationStatus.revoked) throw const InvitationRevoked();
    if (status != GiftInvitationStatus.pending) throw const PermissionDenied();
  }
}
