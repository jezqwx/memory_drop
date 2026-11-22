import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/data/models/gift_firestore_models.dart';
import 'package:memory_drop/domain/entities/gift_capsule.dart';
import 'package:memory_drop/domain/entities/gift_state_transitions.dart';

void main() {
  final createdAt = DateTime.utc(2026, 11, 10, 10);
  final unlockAt = DateTime.utc(2026, 12, 1);

  test('capsule round-trips Timestamp values and derives opening state', () {
    final model = GiftCapsuleModel(
      GiftCapsule(
        id: 'capsule-1',
        ownerUid: 'owner',
        previewTitle: 'A gift',
        lifecycle: CapsuleLifecycle.sealed,
        conditionType: UnlockConditionType.date,
        unlockAt: unlockAt,
        createdAt: createdAt,
        sealedAt: createdAt,
      ),
    );
    final document = model.toFirestore();
    expect(document['unlockAt'], isA<Timestamp>());
    final decoded = GiftCapsuleModel.fromFirestore(
      'capsule-1',
      document,
    ).entity;
    expect(decoded.unlockAt, unlockAt);
    expect(decoded.openingAt(createdAt), CapsuleOpeningState.locked);
    expect(decoded.openingAt(unlockAt), CapsuleOpeningState.unlocked);
  });

  test(
    'six DTOs keep sensitive content separate and optional fields absent',
    () {
      final content = GiftCapsuleContentModel.fromFirestore('capsule-1', {
        'message': 'Secret',
        'createdAt': Timestamp.fromDate(createdAt),
      });
      expect(content.entity.message, 'Secret');
      expect(content.entity.photoPath, isNull);
      expect(content.entity.schemaVersion, 1);

      final invite = GiftInvitationModel.fromFirestore(
        'capsule-1',
        'invite-1',
        {
          'ownerUid': 'owner',
          'channel': 'link',
          'status': 'pending',
          'tokenId': 'token-1',
          'createdAt': Timestamp.fromDate(createdAt),
        },
      );
      expect(invite.entity.recipientUid, isNull);
      expect(invite.entity.status, GiftInvitationStatus.pending);

      final grant = RecipientGrantModel.fromFirestore(
        'capsule-1',
        'recipient',
        {
          'ownerUid': 'owner',
          'recipientUid': 'recipient',
          'invitationId': 'invite-1',
          'active': true,
          'acceptedAt': Timestamp.fromDate(createdAt),
        },
      );
      expect(grant.entity.revokedAt, isNull);
      expect(grant.toFirestore()['invitationId'], 'invite-1');

      final token = InviteTokenModel.fromFirestore('token-1', {
        'capsuleId': 'capsule-1',
        'invitationId': 'invite-1',
        'ownerUid': 'owner',
        'previewTitle': 'A gift',
        'state': 'unused',
        'createdAt': Timestamp.fromDate(createdAt),
        'expiresAt': Timestamp.fromDate(unlockAt),
      });
      expect(token.entity.isClaimableAt(createdAt), isTrue);
      expect(token.entity.isClaimableAt(unlockAt), isFalse);

      final profile = PublicProfileModel.fromFirestore('recipient', {
        'uid': 'recipient',
        'handle': 'recipient_1',
        'displayName': 'Recipient',
        'createdAt': Timestamp.fromDate(createdAt),
      });
      expect(profile.entity.photoUrl, isNull);
      expect(profile.toFirestore()['handle'], 'recipient_1');
    },
  );

  test('unknown server states fail closed and cannot be written back', () {
    final data = <String, dynamic>{
      'ownerUid': 'owner',
      'previewTitle': 'A gift',
      'lifecycle': 'future_state',
      'conditionType': 'date',
      'unlockAt': Timestamp.fromDate(unlockAt),
      'createdAt': Timestamp.fromDate(createdAt),
    };
    final model = GiftCapsuleModel.fromFirestore('capsule-1', data);
    expect(model.entity.lifecycle, CapsuleLifecycle.unknown);
    expect(model.entity.openingAt(unlockAt), CapsuleOpeningState.unavailable);
    expect(model.toFirestore, throwsFormatException);
  });

  test('malformed required values and path mismatch are rejected', () {
    expect(
      () => GiftCapsuleModel.fromFirestore('capsule-1', {
        'ownerUid': 'owner',
        'previewTitle': 'A gift',
        'lifecycle': 'draft',
        'conditionType': 'date',
        'unlockAt': '2026-12-01',
        'createdAt': Timestamp.fromDate(createdAt),
      }),
      throwsFormatException,
    );
    expect(
      () => RecipientGrantModel.fromFirestore('capsule-1', 'recipient', {
        'ownerUid': 'owner',
        'recipientUid': 'stranger',
        'invitationId': 'invite-1',
        'active': true,
        'acceptedAt': Timestamp.fromDate(createdAt),
      }),
      throwsFormatException,
    );
    expect(
      () => GiftInvitationModel.fromFirestore('capsule-1', 'invite-1', {
        'ownerUid': 'owner',
        'channel': 'account',
        'status': 'accepted',
        'recipientUid': 'recipient',
        'createdAt': Timestamp.fromDate(createdAt),
      }),
      throwsFormatException,
    );
  });

  test('create serialization uses server timestamp sentinels', () {
    final model = GiftCapsuleModel(
      GiftCapsule(
        id: 'capsule-1',
        ownerUid: 'owner',
        previewTitle: 'A gift',
        lifecycle: CapsuleLifecycle.draft,
        conditionType: UnlockConditionType.date,
        unlockAt: unlockAt,
        createdAt: createdAt,
      ),
    );
    expect(model.toCreateFirestore()['createdAt'], isA<FieldValue>());
  });

  test('state contracts keep owner and recipient actions separate', () {
    expect(
      GiftStateTransitions.capsule(
        CapsuleLifecycle.draft,
        CapsuleLifecycle.sealed,
        GiftActor.owner,
      ),
      isTrue,
    );
    expect(
      GiftStateTransitions.capsule(
        CapsuleLifecycle.sealed,
        CapsuleLifecycle.draft,
        GiftActor.owner,
      ),
      isFalse,
    );
    expect(
      GiftStateTransitions.invitation(
        GiftInvitationStatus.pending,
        GiftInvitationStatus.accepted,
        GiftActor.recipient,
      ),
      isTrue,
    );
    expect(
      GiftStateTransitions.invitation(
        GiftInvitationStatus.pending,
        GiftInvitationStatus.accepted,
        GiftActor.owner,
      ),
      isFalse,
    );
    expect(
      GiftStateTransitions.token(
        InviteTokenState.claimed,
        InviteTokenState.claimed,
        GiftActor.recipient,
      ),
      isFalse,
    );
  });
}
