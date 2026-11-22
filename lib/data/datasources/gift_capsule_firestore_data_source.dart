import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../models/gift_firestore_models.dart';
import 'gift_firestore_paths.dart';

class GiftCapsuleFirestoreDataSource {
  const GiftCapsuleFirestoreDataSource(this.paths);

  final GiftFirestorePaths paths;

  Future<GiftCapsule> createDraft({
    required String ownerUid,
    required String previewTitle,
    required DateTime unlockAt,
  }) async {
    final reference = paths.capsules.doc();
    final draft = GiftCapsule(
      id: reference.id,
      ownerUid: ownerUid,
      previewTitle: previewTitle.trim(),
      lifecycle: CapsuleLifecycle.draft,
      conditionType: UnlockConditionType.date,
      unlockAt: unlockAt.toUtc(),
      createdAt: DateTime.now().toUtc(),
    );
    await reference.set(GiftCapsuleModel(draft).toCreateFirestore());
    return draft;
  }

  Future<GiftCapsule> createDraftWithContent({
    required String ownerUid,
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  }) async {
    final reference = paths.capsules.doc();
    final draft = GiftCapsule(
      id: reference.id,
      ownerUid: ownerUid,
      previewTitle: previewTitle.trim(),
      lifecycle: CapsuleLifecycle.draft,
      conditionType: UnlockConditionType.date,
      unlockAt: unlockAt.toUtc(),
      createdAt: DateTime.now().toUtc(),
    );
    final content = GiftCapsuleContent(
      capsuleId: reference.id,
      message: message.trim(),
      createdAt: DateTime.now().toUtc(),
    );
    final batch = paths.firestore.batch();
    batch.set(reference, GiftCapsuleModel(draft).toCreateFirestore());
    batch.set(
      paths.content(reference.id),
      GiftCapsuleContentModel(content).toCreateFirestore(),
    );
    await batch.commit();
    return draft;
  }

  Future<GiftCapsule> updateDraftWithContent({
    required String capsuleId,
    required String ownerUid,
    required String previewTitle,
    required String message,
    required DateTime unlockAt,
  }) async {
    final capsuleRef = paths.capsule(capsuleId);
    final contentRef = paths.content(capsuleId);
    return paths.firestore.runTransaction<GiftCapsule>((tx) async {
      final capsuleSnapshot = await tx.get(capsuleRef);
      final contentSnapshot = await tx.get(contentRef);
      final capsule = GiftCapsuleModel.fromFirestore(
        capsuleId,
        requiredData(capsuleSnapshot),
      ).entity;
      if (capsule.ownerUid != ownerUid ||
          capsule.lifecycle != CapsuleLifecycle.draft ||
          !contentSnapshot.exists) {
        throw const PermissionDenied();
      }
      tx.update(capsuleRef, {
        'previewTitle': previewTitle.trim(),
        'unlockAt': Timestamp.fromDate(unlockAt.toUtc()),
      });
      tx.update(contentRef, {'message': message.trim()});
      return GiftCapsule(
        id: capsule.id,
        ownerUid: capsule.ownerUid,
        previewTitle: previewTitle.trim(),
        lifecycle: CapsuleLifecycle.draft,
        conditionType: capsule.conditionType,
        unlockAt: unlockAt.toUtc(),
        createdAt: capsule.createdAt,
      );
    });
  }

  Future<GiftCapsuleContent> saveContent({
    required String capsuleId,
    required String message,
  }) async {
    final reference = paths.content(capsuleId);
    final current = await reference.get(
      const GetOptions(source: Source.server),
    );
    GiftCapsuleContent result;
    if (current.exists) {
      final existing = GiftCapsuleContentModel.fromFirestore(
        capsuleId,
        requiredData(current),
      ).entity;
      await reference.update({'message': message.trim()});
      result = GiftCapsuleContent(
        capsuleId: capsuleId,
        message: message.trim(),
        createdAt: existing.createdAt,
      );
    } else {
      result = GiftCapsuleContent(
        capsuleId: capsuleId,
        message: message.trim(),
        createdAt: DateTime.now().toUtc(),
      );
      await reference.set(GiftCapsuleContentModel(result).toCreateFirestore());
    }
    return result;
  }

  Future<GiftCapsule> sealCapsule(String capsuleId) async {
    final current = await getCapsule(capsuleId);
    if (current.lifecycle != CapsuleLifecycle.draft) {
      throw const PermissionDenied();
    }
    await paths.capsule(capsuleId).update({
      'lifecycle': CapsuleLifecycle.sealed.name,
      'sealedAt': FieldValue.serverTimestamp(),
    });
    return GiftCapsule(
      id: current.id,
      ownerUid: current.ownerUid,
      previewTitle: current.previewTitle,
      lifecycle: CapsuleLifecycle.sealed,
      conditionType: current.conditionType,
      unlockAt: current.unlockAt,
      createdAt: current.createdAt,
      sealedAt: DateTime.now().toUtc(),
    );
  }

  Future<List<GiftCapsule>> getOwnCapsules(String uid) async {
    final snapshot = await paths.capsules
        .where('ownerUid', isEqualTo: uid)
        .limit(50)
        .get(const GetOptions(source: Source.server));
    return snapshot.docs
        .map(
          (document) => GiftCapsuleModel.fromFirestore(
            document.id,
            document.data(),
          ).entity,
        )
        .toList();
  }

  Future<GiftCapsule> getCapsule(String capsuleId) async {
    final snapshot = await paths
        .capsule(capsuleId)
        .get(const GetOptions(source: Source.server));
    return GiftCapsuleModel.fromFirestore(
      capsuleId,
      requiredData(snapshot),
    ).entity;
  }

  Future<GiftCapsuleContent> getContent(String capsuleId) async {
    final snapshot = await paths
        .content(capsuleId)
        .get(const GetOptions(source: Source.server));
    final data = snapshot.data();
    if (data == null) throw const InvitationNotFound();
    return GiftCapsuleContentModel.fromFirestore(capsuleId, data).entity;
  }
}
