import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/memory_drop_model.dart';
import 'drop_cloud_data_source.dart';

class DropFirestoreDataSource implements DropCloudDataSource {
  const DropFirestoreDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _drops(String uid) =>
      _firestore.collection('users').doc(uid).collection('drops');

  @override
  Future<List<MemoryDropModel>> getDrops(String uid) async {
    final snapshot = await _drops(uid)
        .get(const GetOptions(source: Source.server));
    final drops = snapshot.docs.map(_fromDocument).toList();
    drops.sort(
      (a, b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
    return drops;
  }

  @override
  Future<void> ensureOnline(String uid) async {
    await _drops(uid).limit(1).get(const GetOptions(source: Source.server));
  }

  @override
  Future<MemoryDropModel> createDrop({
    required String uid,
    required String title,
    required String message,
    required String location,
    double? latitude,
    double? longitude,
  }) async {
    final document = _drops(uid).doc();
    final createdAt = DateTime.now().toUtc();
    await document.set({
      'title': title,
      'message': message,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'locked': false,
      'isFavorite': false,
      'createdAt': Timestamp.fromDate(createdAt),
    });
    return MemoryDropModel(
      id: document.id,
      title: title,
      message: message,
      location: location,
      latitude: latitude,
      longitude: longitude,
      locked: false,
      isFavorite: false,
      createdAt: createdAt,
    );
  }

  @override
  Future<void> updateFavorite({
    required String uid,
    required String id,
    required bool isFavorite,
  }) => _drops(uid).doc(id).update({'isFavorite': isFavorite});

  @override
  Future<void> updateLocked({
    required String uid,
    required String id,
    required bool locked,
  }) => _drops(uid).doc(id).update({'locked': locked});

  MemoryDropModel _fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return MemoryDropModel(
      id: document.id,
      title: data['title'] as String?,
      message: data['message'] as String?,
      location: data['location'] as String?,
      locked: data['locked'] as bool?,
      isFavorite: data['isFavorite'] as bool?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
    );
  }
}
