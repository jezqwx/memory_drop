import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../models/gift_firestore_models.dart';
import 'gift_firestore_paths.dart';

enum _ProfileCreationStatus { created, profileExists, handleTaken }

class GiftIdentityFirestoreDataSource {
  const GiftIdentityFirestoreDataSource(this.paths);

  final GiftFirestorePaths paths;

  Future<PublicProfile> createProfile({
    required String uid,
    required String handle,
    required String displayName,
  }) async {
    final normalized = normalizeGiftHandle(handle);
    final status = await paths.firestore.runTransaction((transaction) async {
      final profileRef = paths.profile(uid);
      final handleRef = paths.handle(normalized);
      final profile = await transaction.get(profileRef);
      final reservation = await transaction.get(handleRef);
      if (profile.exists) return _ProfileCreationStatus.profileExists;
      if (reservation.exists) return _ProfileCreationStatus.handleTaken;
      final name = displayName.trim();
      transaction.set(handleRef, {'uid': uid, 'schemaVersion': 1});
      transaction.set(profileRef, {
        'uid': uid,
        'handle': normalized,
        if (name.isNotEmpty) 'displayName': name,
        'createdAt': FieldValue.serverTimestamp(),
        'schemaVersion': 1,
      });
      return _ProfileCreationStatus.created;
    });
    if (status == _ProfileCreationStatus.profileExists) {
      throw const ProfileAlreadyExists();
    }
    if (status == _ProfileCreationStatus.handleTaken) {
      throw const HandleAlreadyTaken();
    }
    final snapshot = await paths
        .profile(uid)
        .get(const GetOptions(source: Source.server));
    return PublicProfileModel.fromFirestore(uid, requiredData(snapshot)).entity;
  }

  Future<PublicProfile?> getOwnProfile(String uid) async {
    final snapshot = await paths
        .profile(uid)
        .get(const GetOptions(source: Source.server));
    if (!snapshot.exists) return null;
    return PublicProfileModel.fromFirestore(uid, requiredData(snapshot)).entity;
  }

  Future<PublicProfile?> getByUid(String uid) => getOwnProfile(uid);

  Future<bool> isAvailable(String handle) async {
    final normalized = normalizeGiftHandle(handle);
    final snapshot = await paths
        .handle(normalized)
        .get(const GetOptions(source: Source.server));
    return !snapshot.exists;
  }

  Future<PublicProfile?> findByHandle(String handle) async {
    final normalized = normalizeGiftHandle(handle);
    final handleSnap = await paths
        .handle(normalized)
        .get(const GetOptions(source: Source.server));
    final uid = handleSnap.data()?['uid'];
    if (uid is! String) return null;
    final profile = await paths
        .profile(uid)
        .get(const GetOptions(source: Source.server));
    if (!profile.exists) return null;
    final result = PublicProfileModel.fromFirestore(
      uid,
      requiredData(profile),
    ).entity;
    return result.handle == normalized ? result : null;
  }
}
