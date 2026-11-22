import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gift_capsule.dart';

/// Strict Firestore boundary. Missing optional v1 fields default to null;
/// malformed required fields fail instead of silently granting access.
class _Fields {
  const _Fields(this.data);

  final Map<String, dynamic> data;

  String string(String key) {
    final value = data[key];
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('Missing or invalid $key');
  }

  String? optionalString(String key) {
    final value = data[key];
    if (value == null) return null;
    if (value is String && value.isNotEmpty) return value;
    throw FormatException('Invalid $key');
  }

  bool boolean(String key) {
    final value = data[key];
    if (value is bool) return value;
    throw FormatException('Missing or invalid $key');
  }

  DateTime timestamp(String key) {
    final value = data[key];
    if (value is Timestamp) return value.toDate().toUtc();
    throw FormatException('Missing or invalid $key');
  }

  DateTime? optionalTimestamp(String key) {
    if (data[key] == null) return null;
    return timestamp(key);
  }

  int get schemaVersion {
    final value = data['schemaVersion'];
    if (value == null) return 1;
    if (value is int && value == 1) return 1;
    throw const FormatException('Unsupported schemaVersion');
  }
}

T _state<T extends Enum>(String raw, List<T> values, T unknown) {
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return unknown;
}

String _writeState(Enum value) {
  if (value.name == 'unknown') {
    throw const FormatException('Cannot write an unknown state');
  }
  return value.name;
}

Timestamp _stamp(DateTime value) => Timestamp.fromDate(value.toUtc());

void _putOptional(Map<String, dynamic> data, String key, Object? value) {
  if (value != null) data[key] = value;
}

/// `id` is the document ID and is deliberately absent from document fields.
class GiftCapsuleModel {
  const GiftCapsuleModel(this.entity);

  final GiftCapsule entity;

  factory GiftCapsuleModel.fromFirestore(String id, Map<String, dynamic> data) {
    final fields = _Fields(data);
    final lifecycle = _state(
      fields.string('lifecycle'),
      CapsuleLifecycle.values,
      CapsuleLifecycle.unknown,
    );
    final sealedAt = fields.optionalTimestamp('sealedAt');
    final cancelledAt = fields.optionalTimestamp('cancelledAt');
    if ((lifecycle == CapsuleLifecycle.sealed && sealedAt == null) ||
        (lifecycle == CapsuleLifecycle.cancelled && cancelledAt == null)) {
      throw const FormatException('Missing lifecycle timestamp');
    }
    return GiftCapsuleModel(
      GiftCapsule(
        id: _requiredId(id),
        ownerUid: fields.string('ownerUid'),
        previewTitle: fields.string('previewTitle'),
        lifecycle: lifecycle,
        conditionType: _state(
          fields.string('conditionType'),
          UnlockConditionType.values,
          UnlockConditionType.unknown,
        ),
        unlockAt: fields.timestamp('unlockAt'),
        createdAt: fields.timestamp('createdAt'),
        sealedAt: sealedAt,
        cancelledAt: cancelledAt,
        schemaVersion: fields.schemaVersion,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    final result = <String, dynamic>{
      'ownerUid': entity.ownerUid,
      'previewTitle': entity.previewTitle,
      'lifecycle': _writeState(entity.lifecycle),
      'conditionType': _writeState(entity.conditionType),
      'unlockAt': _stamp(entity.unlockAt),
      'createdAt': _stamp(entity.createdAt),
      'schemaVersion': entity.schemaVersion,
    };
    _putOptional(result, 'sealedAt', _optionalStamp(entity.sealedAt));
    _putOptional(result, 'cancelledAt', _optionalStamp(entity.cancelledAt));
    return result;
  }

  /// Create commands use server time so Firestore Rules can verify createdAt.
  Map<String, dynamic> toCreateFirestore() =>
      toFirestore()..['createdAt'] = FieldValue.serverTimestamp();
}

class GiftCapsuleContentModel {
  const GiftCapsuleContentModel(this.entity);

  final GiftCapsuleContent entity;

  factory GiftCapsuleContentModel.fromFirestore(
    String capsuleId,
    Map<String, dynamic> data,
  ) {
    final fields = _Fields(data);
    return GiftCapsuleContentModel(
      GiftCapsuleContent(
        capsuleId: _requiredId(capsuleId),
        message: fields.string('message'),
        createdAt: fields.timestamp('createdAt'),
        photoPath: fields.optionalString('photoPath'),
        schemaVersion: fields.schemaVersion,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    final result = <String, dynamic>{
      'message': entity.message,
      'createdAt': _stamp(entity.createdAt),
      'schemaVersion': entity.schemaVersion,
    };
    _putOptional(result, 'photoPath', entity.photoPath);
    return result;
  }

  Map<String, dynamic> toCreateFirestore() =>
      toFirestore()..['createdAt'] = FieldValue.serverTimestamp();
}

class GiftInvitationModel {
  const GiftInvitationModel(this.entity);

  final GiftInvitation entity;

  factory GiftInvitationModel.fromFirestore(
    String capsuleId,
    String invitationId,
    Map<String, dynamic> data,
  ) {
    final fields = _Fields(data);
    final storedCapsuleId = fields.optionalString('capsuleId');
    if (storedCapsuleId != null && storedCapsuleId != capsuleId) {
      throw const FormatException('Invitation capsule ID mismatch');
    }
    final channel = _state(
      fields.string('channel'),
      GiftInvitationChannel.values,
      GiftInvitationChannel.unknown,
    );
    final status = _state(
      fields.string('status'),
      GiftInvitationStatus.values,
      GiftInvitationStatus.unknown,
    );
    final recipientUid = fields.optionalString('recipientUid');
    final tokenId = fields.optionalString('tokenId');
    final acceptedAt = fields.optionalTimestamp('acceptedAt');
    final declinedAt = fields.optionalTimestamp('declinedAt');
    final revokedAt = fields.optionalTimestamp('revokedAt');
    if ((channel == GiftInvitationChannel.account && recipientUid == null) ||
        (channel == GiftInvitationChannel.link && tokenId == null) ||
        (status == GiftInvitationStatus.accepted &&
            (recipientUid == null || acceptedAt == null)) ||
        (status == GiftInvitationStatus.declined &&
            (recipientUid == null || declinedAt == null)) ||
        (status == GiftInvitationStatus.revoked && revokedAt == null)) {
      throw const FormatException('Invalid invitation state');
    }
    return GiftInvitationModel(
      GiftInvitation(
        id: _requiredId(invitationId),
        capsuleId: _requiredId(capsuleId),
        ownerUid: fields.string('ownerUid'),
        recipientUid: recipientUid,
        channel: channel,
        status: status,
        tokenId: tokenId,
        createdAt: fields.timestamp('createdAt'),
        acceptedAt: acceptedAt,
        declinedAt: declinedAt,
        revokedAt: revokedAt,
        schemaVersion: fields.schemaVersion,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    final result = <String, dynamic>{
      'capsuleId': entity.capsuleId,
      'ownerUid': entity.ownerUid,
      'channel': _writeState(entity.channel),
      'status': _writeState(entity.status),
      'createdAt': _stamp(entity.createdAt),
      'schemaVersion': entity.schemaVersion,
    };
    _putOptional(result, 'recipientUid', entity.recipientUid);
    _putOptional(result, 'tokenId', entity.tokenId);
    _putOptional(result, 'acceptedAt', _optionalStamp(entity.acceptedAt));
    _putOptional(result, 'declinedAt', _optionalStamp(entity.declinedAt));
    _putOptional(result, 'revokedAt', _optionalStamp(entity.revokedAt));
    return result;
  }

  Map<String, dynamic> toCreateFirestore() =>
      toFirestore()..['createdAt'] = FieldValue.serverTimestamp();
}

class RecipientGrantModel {
  const RecipientGrantModel(this.entity);

  final RecipientGrant entity;

  factory RecipientGrantModel.fromFirestore(
    String capsuleId,
    String recipientUid,
    Map<String, dynamic> data,
  ) {
    final fields = _Fields(data);
    final storedUid = fields.string('recipientUid');
    if (storedUid != recipientUid) {
      throw const FormatException('Grant recipient does not match its path');
    }
    final active = fields.boolean('active');
    final revokedAt = fields.optionalTimestamp('revokedAt');
    if (!active && revokedAt == null) {
      throw const FormatException('Revoked grant has no timestamp');
    }
    return RecipientGrantModel(
      RecipientGrant(
        capsuleId: _requiredId(capsuleId),
        ownerUid: fields.string('ownerUid'),
        recipientUid: storedUid,
        invitationId: fields.string('invitationId'),
        active: active,
        acceptedAt: fields.timestamp('acceptedAt'),
        revokedAt: revokedAt,
        schemaVersion: fields.schemaVersion,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    final result = <String, dynamic>{
      'ownerUid': entity.ownerUid,
      'recipientUid': entity.recipientUid,
      'invitationId': entity.invitationId,
      'active': entity.active,
      'acceptedAt': _stamp(entity.acceptedAt),
      'schemaVersion': entity.schemaVersion,
    };
    _putOptional(result, 'revokedAt', _optionalStamp(entity.revokedAt));
    return result;
  }

  Map<String, dynamic> toCreateFirestore() =>
      toFirestore()..['acceptedAt'] = FieldValue.serverTimestamp();
}

class InviteTokenModel {
  const InviteTokenModel(this.entity);

  final InviteToken entity;

  factory InviteTokenModel.fromFirestore(
    String tokenId,
    Map<String, dynamic> data,
  ) {
    final fields = _Fields(data);
    final state = _state(
      fields.string('state'),
      InviteTokenState.values,
      InviteTokenState.unknown,
    );
    final claimedByUid = fields.optionalString('claimedByUid');
    final claimedAt = fields.optionalTimestamp('claimedAt');
    if (state == InviteTokenState.claimed &&
        (claimedByUid == null || claimedAt == null)) {
      throw const FormatException('Claimed token has no claimant');
    }
    return InviteTokenModel(
      InviteToken(
        id: _requiredId(tokenId),
        capsuleId: fields.string('capsuleId'),
        invitationId: fields.string('invitationId'),
        ownerUid: fields.string('ownerUid'),
        previewTitle: fields.string('previewTitle'),
        state: state,
        createdAt: fields.timestamp('createdAt'),
        expiresAt: fields.timestamp('expiresAt'),
        claimedByUid: claimedByUid,
        claimedAt: claimedAt,
        schemaVersion: fields.schemaVersion,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    final result = <String, dynamic>{
      'capsuleId': entity.capsuleId,
      'invitationId': entity.invitationId,
      'ownerUid': entity.ownerUid,
      'previewTitle': entity.previewTitle,
      'state': _writeState(entity.state),
      'createdAt': _stamp(entity.createdAt),
      'expiresAt': _stamp(entity.expiresAt),
      'schemaVersion': entity.schemaVersion,
    };
    _putOptional(result, 'claimedByUid', entity.claimedByUid);
    _putOptional(result, 'claimedAt', _optionalStamp(entity.claimedAt));
    return result;
  }

  Map<String, dynamic> toCreateFirestore() =>
      toFirestore()..['createdAt'] = FieldValue.serverTimestamp();
}

class PublicProfileModel {
  const PublicProfileModel(this.entity);

  final PublicProfile entity;

  factory PublicProfileModel.fromFirestore(
    String uid,
    Map<String, dynamic> data,
  ) {
    final fields = _Fields(data);
    if (fields.string('uid') != uid) {
      throw const FormatException('Public profile UID mismatch');
    }
    return PublicProfileModel(
      PublicProfile(
        uid: _requiredId(uid),
        handle: fields.string('handle'),
        displayName: fields.optionalString('displayName') ?? '',
        photoUrl: fields.optionalString('photoUrl'),
        createdAt: fields.timestamp('createdAt'),
        schemaVersion: fields.schemaVersion,
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    final result = <String, dynamic>{
      'uid': entity.uid,
      'handle': entity.handle,
      if (entity.displayName.isNotEmpty) 'displayName': entity.displayName,
      'createdAt': _stamp(entity.createdAt),
      'schemaVersion': entity.schemaVersion,
    };
    _putOptional(result, 'photoUrl', entity.photoUrl);
    return result;
  }

  Map<String, dynamic> toCreateFirestore() =>
      toFirestore()..['createdAt'] = FieldValue.serverTimestamp();
}

String _requiredId(String value) {
  if (value.isEmpty) throw const FormatException('Empty document ID');
  return value;
}

Timestamp? _optionalStamp(DateTime? value) =>
    value == null ? null : _stamp(value);
