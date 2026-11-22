import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../../domain/entities/gift_inbox_item.dart';
import '../models/gift_firestore_models.dart';
import 'gift_firestore_paths.dart';
import 'gift_invite_token_generator.dart';

class GiftTokenFirestoreDataSource {
  const GiftTokenFirestoreDataSource(this.paths, this.generator);

  final GiftFirestorePaths paths;
  final GiftInviteTokenGenerator generator;

  static final _validToken = RegExp(r'^[A-Za-z0-9_-]{32}$');

  Future<InviteToken> preview(String rawToken, String uid) async {
    if (!_validToken.hasMatch(rawToken)) throw const InvitationNotFound();
    final snapshot = await paths
        .token(rawToken)
        .get(const GetOptions(source: Source.server));
    final token = InviteTokenModel.fromFirestore(
      rawToken,
      requiredData(snapshot),
    ).entity;
    if (token.ownerUid == uid) throw const PermissionDenied();
    if (token.state == InviteTokenState.revoked) {
      throw const InvitationRevoked();
    }
    if (token.state == InviteTokenState.claimed) throw const AlreadyClaimed();
    if (token.state != InviteTokenState.unused ||
        !token.expiresAt.isAfter(DateTime.now().toUtc())) {
      throw const InvitationExpired();
    }
    return token;
  }

  Future<CreatedGiftToken> create({
    required GiftCapsule capsule,
    required Duration validity,
  }) async {
    if (capsule.lifecycle != CapsuleLifecycle.sealed ||
        validity <= Duration.zero ||
        validity > const Duration(days: 30)) {
      throw const PermissionDenied();
    }
    final token = generator.generate();
    final invite = paths.invitations(capsule.id).doc();
    final expiresAt = DateTime.now().toUtc().add(validity);
    final batch = paths.firestore.batch();
    batch.set(invite, {
      'ownerUid': capsule.ownerUid,
      'channel': 'link',
      'status': 'pending',
      'tokenId': token,
      'createdAt': FieldValue.serverTimestamp(),
      'schemaVersion': 1,
    });
    batch.set(paths.token(token), {
      'capsuleId': capsule.id,
      'invitationId': invite.id,
      'ownerUid': capsule.ownerUid,
      'previewTitle': capsule.previewTitle,
      'state': 'unused',
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'schemaVersion': 1,
    });
    await batch.commit();
    return CreatedGiftToken(
      token: token,
      capsuleId: capsule.id,
      invitationId: invite.id,
      expiresAt: expiresAt,
    );
  }

  Future<GiftInvitation> claim(String rawToken, String uid) async {
    if (!_validToken.hasMatch(rawToken)) {
      throw const InvitationNotFound();
    }
    final tokenRef = paths.token(rawToken);
    final result = await paths.firestore
        .runTransaction<
          ({InviteTokenState state, String? capsuleId, String? invitationId})
        >((tx) async {
          final snapshot = await tx.get(tokenRef);
          if (!snapshot.exists) {
            return (
              state: InviteTokenState.unknown,
              capsuleId: null,
              invitationId: null,
            );
          }
          final token = InviteTokenModel.fromFirestore(
            rawToken,
            requiredData(snapshot),
          ).entity;
          if (token.ownerUid == uid || token.state != InviteTokenState.unused) {
            return (state: token.state, capsuleId: null, invitationId: null);
          }
          if (!token.expiresAt.isAfter(DateTime.now().toUtc())) {
            return (
              state: InviteTokenState.expired,
              capsuleId: null,
              invitationId: null,
            );
          }
          tx.update(tokenRef, {
            'state': 'claimed',
            'claimedByUid': uid,
            'claimedAt': FieldValue.serverTimestamp(),
          });
          tx.update(paths.invitation(token.capsuleId, token.invitationId), {
            'recipientUid': uid,
          });
          tx.set(paths.inbox(uid).doc(token.invitationId), {
            'capsuleId': token.capsuleId,
            'ownerUid': token.ownerUid,
            'previewTitle': token.previewTitle,
            'channel': 'link',
            'createdAt': FieldValue.serverTimestamp(),
            'schemaVersion': 1,
          });
          return (
            state: InviteTokenState.unused,
            capsuleId: token.capsuleId,
            invitationId: token.invitationId,
          );
        });
    if (result.capsuleId == null || result.invitationId == null) {
      switch (result.state) {
        case InviteTokenState.revoked:
          throw const InvitationRevoked();
        case InviteTokenState.claimed:
          throw const AlreadyClaimed();
        case InviteTokenState.unused:
          throw const PermissionDenied();
        case InviteTokenState.expired:
          throw const InvitationExpired();
        case InviteTokenState.unknown:
          throw const InvitationNotFound();
      }
    }
    final snapshot = await paths
        .invitation(result.capsuleId!, result.invitationId!)
        .get(const GetOptions(source: Source.server));
    return GiftInvitationModel.fromFirestore(
      result.capsuleId!,
      result.invitationId!,
      requiredData(snapshot),
    ).entity;
  }
}
