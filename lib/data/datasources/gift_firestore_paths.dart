import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gift_failure.dart';

class GiftFirestorePaths {
  const GiftFirestorePaths(this.firestore);

  final FirebaseFirestore firestore;

  CollectionReference<Map<String, dynamic>> get capsules =>
      firestore.collection('capsules');

  DocumentReference<Map<String, dynamic>> capsule(String id) =>
      capsules.doc(id);

  DocumentReference<Map<String, dynamic>> content(String id) =>
      capsule(id).collection('content').doc('payload');

  CollectionReference<Map<String, dynamic>> invitations(String id) =>
      capsule(id).collection('invitations');

  DocumentReference<Map<String, dynamic>> invitation(
    String id,
    String invitationId,
  ) => invitations(id).doc(invitationId);

  DocumentReference<Map<String, dynamic>> grant(String id, String uid) =>
      capsule(id).collection('grants').doc(uid);

  CollectionReference<Map<String, dynamic>> inbox(String uid) =>
      firestore.collection('users').doc(uid).collection('inbox');

  DocumentReference<Map<String, dynamic>> token(String tokenId) =>
      firestore.collection('inviteTokens').doc(tokenId);

  DocumentReference<Map<String, dynamic>> handle(String handle) =>
      firestore.collection('handles').doc(handle);

  DocumentReference<Map<String, dynamic>> profile(String uid) =>
      firestore.collection('publicProfiles').doc(uid);
}

Map<String, dynamic> requiredData(
  DocumentSnapshot<Map<String, dynamic>> snapshot,
) {
  final data = snapshot.data();
  if (data == null) throw const InvitationNotFound();
  return data;
}

const _reservedGiftHandles = {
  'admin',
  'support',
  'memorydrop',
  'moderator',
  'system',
};

String _giftHandleText(String handle) =>
    handle.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();

bool isReservedGiftHandle(String handle) =>
    _reservedGiftHandles.contains(_giftHandleText(handle));

String normalizeGiftHandle(String handle) {
  final normalized = _giftHandleText(handle);
  if (!RegExp(r'^[a-z][a-z0-9_]{2,19}$').hasMatch(normalized) ||
      isReservedGiftHandle(handle)) {
    throw const UnknownFailure();
  }
  return normalized;
}
