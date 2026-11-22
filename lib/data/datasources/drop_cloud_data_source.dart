import '../models/memory_drop_model.dart';

/// Remote operations for the signed-in user's drops.
abstract class DropCloudDataSource {
  Future<List<MemoryDropModel>> getDrops(String uid);

  Future<void> ensureOnline(String uid);

  Future<MemoryDropModel> createDrop({
    required String uid,
    required String title,
    required String message,
    required String location,
    double? latitude,
    double? longitude,
  });

  Future<void> updateFavorite({
    required String uid,
    required String id,
    required bool isFavorite,
  });

  Future<void> updateLocked({
    required String uid,
    required String id,
    required bool locked,
  });
}
