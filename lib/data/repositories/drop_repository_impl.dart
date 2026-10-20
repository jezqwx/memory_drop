import 'package:firebase_core/firebase_core.dart';

import '../../domain/entities/memory_drop.dart';
import '../../domain/repositories/drop_repository.dart';
import '../datasources/drop_cloud_data_source.dart';
import '../local/drop_local_data_source.dart';
import '../models/memory_drop_model.dart';

class DropRepositoryImpl implements DropRepository {
  DropRepositoryImpl(this.remoteDataSource, this.localDataSource);

  final DropCloudDataSource remoteDataSource;
  final DropLocalDataSource localDataSource;

  @override
  Future<List<MemoryDrop>> getDrops({required String uid}) async {
    try {
      final remote = await remoteDataSource.getDrops(uid);
      final synced = await _syncPendingFavorites(uid, remote);
      await localDataSource.saveDrops(uid, synced);
      return synced.map((model) => model.toEntity()).toList();
    } catch (error) {
      if (!_isOfflineError(error) || !localDataSource.hasCache(uid)) rethrow;
      return localDataSource
          .getCachedDrops(uid)
          .map((model) => model.toEntity())
          .toList();
    }
  }

  @override
  Future<MemoryDrop> createDrop({
    required String uid,
    required String title,
    required String message,
    required String location,
  }) async {
    final model = await remoteDataSource.createDrop(
      uid: uid,
      title: title,
      message: message,
      location: location,
    );
    final cached = localDataSource.getCachedDrops(uid);
    await localDataSource.saveDrops(uid, [model, ...cached]);
    return model.toEntity();
  }

  @override
  Future<MemoryDrop> updateFavorite({
    required String uid,
    required MemoryDrop drop,
    required bool isFavorite,
  }) async {
    try {
      await remoteDataSource.updateFavorite(
        uid: uid,
        id: drop.id,
        isFavorite: isFavorite,
      );
      await localDataSource.removePendingFavorite(uid, drop.id);
    } catch (error) {
      if (!_isOfflineError(error)) rethrow;
      await localDataSource.queueFavorite(uid, drop.id, isFavorite);
    }

    final updatedDrop = drop.copyWith(isFavorite: isFavorite);
    final cached = localDataSource.getCachedDrops(uid);
    await localDataSource.saveDrops(
      uid,
      cached.map((model) {
        return model.id == drop.id
            ? MemoryDropModel.fromEntity(updatedDrop)
            : model;
      }).toList(),
    );
    return updatedDrop;
  }

  Future<List<MemoryDropModel>> _syncPendingFavorites(
    String uid,
    List<MemoryDropModel> remote,
  ) async {
    final pending = localDataSource.getPendingFavorites(uid);
    if (pending.isEmpty) return remote;

    for (final entry in pending.entries) {
      if (!remote.any((drop) => drop.id == entry.key)) {
        await localDataSource.removePendingFavorite(uid, entry.key);
        continue;
      }
      try {
        await remoteDataSource.updateFavorite(
          uid: uid,
          id: entry.key,
          isFavorite: entry.value,
        );
        await localDataSource.removePendingFavorite(uid, entry.key);
      } catch (error) {
        if (!_isOfflineError(error)) rethrow;
      }
    }

    return remote.map((model) {
      final favorite = pending[model.id];
      return favorite == null ? model : _withFavorite(model, favorite);
    }).toList();
  }

  MemoryDropModel _withFavorite(MemoryDropModel model, bool isFavorite) =>
      MemoryDropModel(
        id: model.id,
        title: model.title,
        message: model.message,
        location: model.location,
        locked: model.locked,
        isFavorite: isFavorite,
        createdAt: model.createdAt,
      );

  bool _isOfflineError(Object error) =>
      error is FirebaseException &&
      const {
        'unavailable',
        'deadline-exceeded',
        'network-request-failed',
      }.contains(error.code);
}
