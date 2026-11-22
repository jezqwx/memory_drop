import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';

import '../../domain/entities/memory_drop.dart';
import '../../domain/repositories/drop_repository.dart';
import '../datasources/drop_cloud_data_source.dart';
import '../local/drop_local_data_source.dart';
import '../models/memory_drop_model.dart';

class DropRepositoryImpl implements DropRepository {
  DropRepositoryImpl(
    this.remoteDataSource,
    this.localDataSource, {
    this.remoteTimeout = const Duration(seconds: 8),
  });

  final DropCloudDataSource remoteDataSource;
  final DropLocalDataSource localDataSource;
  final Duration remoteTimeout;

  @override
  Future<List<MemoryDrop>> getDrops({required String uid}) async {
    try {
      final remote = await remoteDataSource
          .getDrops(uid)
          .timeout(remoteTimeout);
      final favoritesSynced = await _syncPendingFavorites(uid, remote);
      final synced = await _syncPendingLocks(uid, favoritesSynced);
      final cachedById = {
        for (final drop in localDataSource.getCachedDrops(uid)) drop.id: drop,
      };
      final withLocalPhotos = synced
          .map(
            (drop) => MemoryDropModel(
              id: drop.id,
              title: drop.title,
              message: drop.message,
              location: drop.location,
              locked: drop.locked,
              isFavorite: drop.isFavorite,
              createdAt: drop.createdAt,
              latitude: drop.latitude,
              longitude: drop.longitude,
              localPhotoBase64: cachedById[drop.id]?.localPhotoBase64,
            ),
          )
          .toList();
      await localDataSource.saveDrops(uid, withLocalPhotos);
      return withLocalPhotos.map((model) => model.toEntity()).toList();
    } catch (error) {
      if (!_isOfflineError(error) || !localDataSource.hasCache(uid)) rethrow;
      return _overlayPendingLocks(
        _overlayPendingFavorites(
          localDataSource.getCachedDrops(uid),
          localDataSource.getPendingFavorites(uid),
        ),
        localDataSource.getPendingLocks(uid),
      ).map((model) => model.toEntity()).toList();
    }
  }

  @override
  Future<MemoryDrop> createDrop({
    required String uid,
    required String title,
    required String message,
    required String location,
    double? latitude,
    double? longitude,
    Uint8List? photoBytes,
  }) async {
    await remoteDataSource.ensureOnline(uid).timeout(remoteTimeout);
    final model = await remoteDataSource.createDrop(
      uid: uid,
      title: title,
      message: message,
      location: location,
      latitude: latitude,
      longitude: longitude,
    );
    final created = model.toEntity().copyWith(photoBytes: photoBytes);
    final cached = localDataSource.getCachedDrops(uid);
    await localDataSource.saveDrops(uid, [
      MemoryDropModel.fromEntity(created),
      ...cached,
    ]);
    return created;
  }

  @override
  Future<MemoryDrop> updateFavorite({
    required String uid,
    required MemoryDrop drop,
    required bool isFavorite,
  }) async {
    final updatedDrop = drop.copyWith(isFavorite: isFavorite);
    final previousPending = localDataSource.getPendingFavorites(uid);
    final cached = localDataSource.getCachedDrops(uid);
    await localDataSource.queueFavorite(uid, drop.id, isFavorite);
    await localDataSource.saveDrops(
      uid,
      cached.map((model) {
        return model.id == drop.id
            ? MemoryDropModel.fromEntity(updatedDrop)
            : model;
      }).toList(),
    );

    try {
      await remoteDataSource
          .updateFavorite(uid: uid, id: drop.id, isFavorite: isFavorite)
          .timeout(remoteTimeout);
    } catch (error) {
      if (_isOfflineError(error)) return updatedDrop;
      if (localDataSource.getPendingFavorites(uid)[drop.id] == isFavorite) {
        if (previousPending.containsKey(drop.id)) {
          await localDataSource.queueFavorite(
            uid,
            drop.id,
            previousPending[drop.id]!,
          );
        } else {
          await localDataSource.removePendingFavorite(uid, drop.id);
        }
        final currentCache = localDataSource.getCachedDrops(uid);
        await localDataSource.saveDrops(
          uid,
          currentCache.map((model) {
            return model.id == drop.id
                ? MemoryDropModel.fromEntity(drop)
                : model;
          }).toList(),
        );
      }
      rethrow;
    }

    if (localDataSource.getPendingFavorites(uid)[drop.id] == isFavorite) {
      await localDataSource.removePendingFavorite(uid, drop.id);
    }
    return updatedDrop;
  }

  @override
  Future<MemoryDrop> updateLocked({
    required String uid,
    required MemoryDrop drop,
    required bool locked,
  }) async {
    final updatedDrop = drop.copyWith(locked: locked);
    final previousPending = localDataSource.getPendingLocks(uid);
    final cached = localDataSource.getCachedDrops(uid);
    await localDataSource.queueLock(uid, drop.id, locked);
    await localDataSource.saveDrops(
      uid,
      cached.map((model) {
        return model.id == drop.id
            ? MemoryDropModel.fromEntity(updatedDrop)
            : model;
      }).toList(),
    );

    try {
      await remoteDataSource
          .updateLocked(uid: uid, id: drop.id, locked: locked)
          .timeout(remoteTimeout);
    } catch (error) {
      if (_isOfflineError(error)) return updatedDrop;
      if (localDataSource.getPendingLocks(uid)[drop.id] == locked) {
        if (previousPending.containsKey(drop.id)) {
          await localDataSource.queueLock(
            uid,
            drop.id,
            previousPending[drop.id]!,
          );
        } else {
          await localDataSource.removePendingLock(uid, drop.id);
        }
        final currentCache = localDataSource.getCachedDrops(uid);
        await localDataSource.saveDrops(
          uid,
          currentCache.map((model) {
            return model.id == drop.id
                ? MemoryDropModel.fromEntity(drop)
                : model;
          }).toList(),
        );
      }
      rethrow;
    }

    if (localDataSource.getPendingLocks(uid)[drop.id] == locked) {
      await localDataSource.removePendingLock(uid, drop.id);
    }
    return updatedDrop;
  }

  Future<List<MemoryDropModel>> _syncPendingFavorites(
    String uid,
    List<MemoryDropModel> remote,
  ) async {
    final pending = localDataSource.getPendingFavorites(uid);
    if (pending.isEmpty) return remote;

    for (final entry in pending.entries) {
      final remoteIndex = remote.indexWhere((drop) => drop.id == entry.key);
      if (remoteIndex < 0 ||
          (remote[remoteIndex].isFavorite ?? false) == entry.value) {
        if (localDataSource.getPendingFavorites(uid)[entry.key] ==
            entry.value) {
          await localDataSource.removePendingFavorite(uid, entry.key);
        }
        continue;
      }
      try {
        await remoteDataSource
            .updateFavorite(uid: uid, id: entry.key, isFavorite: entry.value)
            .timeout(remoteTimeout);
        if (localDataSource.getPendingFavorites(uid)[entry.key] ==
            entry.value) {
          await localDataSource.removePendingFavorite(uid, entry.key);
        }
      } catch (error) {
        if (!_isOfflineError(error)) rethrow;
      }
    }

    return _overlayPendingFavorites(remote, {
      ...pending,
      ...localDataSource.getPendingFavorites(uid),
    });
  }

  Future<List<MemoryDropModel>> _syncPendingLocks(
    String uid,
    List<MemoryDropModel> remote,
  ) async {
    final pending = localDataSource.getPendingLocks(uid);
    if (pending.isEmpty) return remote;

    for (final entry in pending.entries) {
      final remoteIndex = remote.indexWhere((drop) => drop.id == entry.key);
      if (remoteIndex < 0 ||
          (remote[remoteIndex].locked ?? false) == entry.value) {
        if (localDataSource.getPendingLocks(uid)[entry.key] == entry.value) {
          await localDataSource.removePendingLock(uid, entry.key);
        }
        continue;
      }
      try {
        await remoteDataSource
            .updateLocked(uid: uid, id: entry.key, locked: entry.value)
            .timeout(remoteTimeout);
        if (localDataSource.getPendingLocks(uid)[entry.key] == entry.value) {
          await localDataSource.removePendingLock(uid, entry.key);
        }
      } catch (error) {
        if (!_isOfflineError(error)) rethrow;
      }
    }

    return _overlayPendingLocks(remote, {
      ...pending,
      ...localDataSource.getPendingLocks(uid),
    });
  }

  List<MemoryDropModel> _overlayPendingFavorites(
    List<MemoryDropModel> drops,
    Map<String, bool> pending,
  ) {
    return drops.map((model) {
      final favorite = pending[model.id];
      return favorite == null ? model : _withFavorite(model, favorite);
    }).toList();
  }

  List<MemoryDropModel> _overlayPendingLocks(
    List<MemoryDropModel> drops,
    Map<String, bool> pending,
  ) {
    return drops.map((model) {
      final locked = pending[model.id];
      return locked == null ? model : _withLocked(model, locked);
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
        latitude: model.latitude,
        longitude: model.longitude,
        localPhotoBase64: model.localPhotoBase64,
      );

  MemoryDropModel _withLocked(MemoryDropModel model, bool locked) =>
      MemoryDropModel(
        id: model.id,
        title: model.title,
        message: model.message,
        location: model.location,
        locked: locked,
        isFavorite: model.isFavorite,
        createdAt: model.createdAt,
        latitude: model.latitude,
        longitude: model.longitude,
        localPhotoBase64: model.localPhotoBase64,
      );

  bool _isOfflineError(Object error) =>
      error is TimeoutException ||
      (error is FirebaseException &&
          const {
            'unavailable',
            'deadline-exceeded',
            'network-request-failed',
          }.contains(error.code));
}
