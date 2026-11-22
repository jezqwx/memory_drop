import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:memory_drop/data/local/drop_local_data_source.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';
import 'package:memory_drop/data/repositories/drop_repository_impl.dart';

import 'support/fake_drop_cloud_data_source.dart';

class _CountingCloud extends FakeDropCloudDataSource {
  int favoriteWrites = 0;

  @override
  Future<void> updateFavorite({
    required String uid,
    required String id,
    required bool isFavorite,
  }) async {
    favoriteWrites++;
    await super.updateFavorite(uid: uid, id: id, isFavorite: isFavorite);
  }
}

class _HangingCloud extends FakeDropCloudDataSource {
  final favoriteGate = Completer<void>();
  int favoriteWrites = 0;

  @override
  Future<void> updateFavorite({
    required String uid,
    required String id,
    required bool isFavorite,
  }) async {
    favoriteWrites++;
    await favoriteGate.future;
    await super.updateFavorite(uid: uid, id: id, isFavorite: isFavorite);
  }
}

void main() {
  late Directory temporaryDirectory;
  late FakeDropCloudDataSource cloud;
  late DropLocalDataSource local;
  late DropRepositoryImpl repository;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'memory_drop_test_',
    );
    Hive.init(temporaryDirectory.path);
    await Hive.openBox(DropLocalDataSource.boxName);
    cloud = FakeDropCloudDataSource();
    local = DropLocalDataSource();
    repository = DropRepositoryImpl(cloud, local);
  });

  tearDown(() async {
    await Hive.close();
    await temporaryDirectory.delete(recursive: true);
  });

  test(
    'Firestore read is cached per uid and offline fallback stays private',
    () async {
      cloud.seed(
        'user-a',
        MemoryDropModel(
          id: 'drop-a',
          title: 'Private A',
          message: 'A message',
          location: 'A place',
          locked: false,
          createdAt: DateTime.utc(2026, 10, 20),
        ),
      );
      final online = await repository.getDrops(uid: 'user-a');
      expect(online.single.message, 'A message');
      expect(local.hasCache('user-a'), isTrue);

      cloud.readError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
      expect((await repository.getDrops(uid: 'user-a')).single.id, 'drop-a');
      await expectLater(
        repository.getDrops(uid: 'user-b'),
        throwsA(isA<FirebaseException>()),
      );

      cloud.readError = null;
      expect(await repository.getDrops(uid: 'user-b'), isEmpty);
      cloud.readError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
      expect(await repository.getDrops(uid: 'user-b'), isEmpty);
    },
  );

  test('Create writes only to the current user and updates Hive', () async {
    final created = await repository.createDrop(
      uid: 'user-a',
      title: 'New memory',
      message: 'Hello',
      location: 'Almaty',
    );
    expect(cloud.find('user-a', created.id)?.message, 'Hello');
    expect(cloud.find('user-b', created.id), isNull);
    expect(local.getCachedDrops('user-a').single.id, created.id);
    expect(local.getCachedDrops('user-b'), isEmpty);
  });

  test('Offline create stops before queuing a Firestore write', () async {
    cloud.readError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );

    await expectLater(
      repository.createDrop(
        uid: 'user-a',
        title: 'New memory',
        message: 'Hello',
        location: 'Almaty',
      ),
      throwsA(isA<FirebaseException>()),
    );
    expect(cloud.find('user-a', 'drop-1'), isNull);
    expect(local.hasCache('user-a'), isFalse);
  });

  test('Online favorite updates Firestore and Hive without a retry', () async {
    final countingCloud = _CountingCloud();
    cloud = countingCloud;
    repository = DropRepositoryImpl(cloud, local);
    cloud.seed(
      'user-a',
      const MemoryDropModel(
        id: 'drop-a',
        title: 'Memory',
        location: 'A',
        isFavorite: false,
      ),
    );
    final drop = (await repository.getDrops(uid: 'user-a')).single;

    final updated = await repository.updateFavorite(
      uid: 'user-a',
      drop: drop,
      isFavorite: true,
    );
    expect(updated.isFavorite, isTrue);
    expect(cloud.find('user-a', 'drop-a')?.isFavorite, isTrue);
    expect(local.getCachedDrops('user-a').single.isFavorite, isTrue);
    expect(local.getPendingFavorites('user-a'), isEmpty);

    await repository.getDrops(uid: 'user-a');
    expect(countingCloud.favoriteWrites, 1);
  });

  test(
    'Lock and reopen persist in Firestore and Hive without losing text',
    () async {
      cloud.seed(
        'user-a',
        const MemoryDropModel(
          id: 'drop-a',
          title: 'Memory',
          message: 'Private text',
          location: 'Almaty',
          locked: false,
        ),
      );
      final original = (await repository.getDrops(uid: 'user-a')).single;
      final closed = await repository.updateLocked(
        uid: 'user-a',
        drop: original,
        locked: true,
      );
      expect(closed.locked, isTrue);
      expect(cloud.find('user-a', 'drop-a')?.locked, isTrue);
      expect(local.getCachedDrops('user-a').single.locked, isTrue);
      expect(cloud.find('user-a', 'drop-a')?.message, 'Private text');
      expect(local.getPendingLocks('user-a'), isEmpty);

      final reopened = await repository.updateLocked(
        uid: 'user-a',
        drop: closed,
        locked: false,
      );
      expect(reopened.locked, isFalse);
      expect(cloud.find('user-a', 'drop-a')?.locked, isFalse);
      expect(local.getCachedDrops('user-a').single.message, 'Private text');
    },
  );

  test('Offline lock survives restart and synchronizes when online', () async {
    cloud.seed(
      'user-a',
      const MemoryDropModel(
        id: 'drop-a',
        title: 'Memory',
        message: 'Private text',
        location: 'Almaty',
        locked: false,
      ),
    );
    final original = (await repository.getDrops(uid: 'user-a')).single;
    cloud.lockError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );
    await repository.updateLocked(uid: 'user-a', drop: original, locked: true);
    expect(local.getPendingLocks('user-a')['drop-a'], isTrue);
    expect(cloud.find('user-a', 'drop-a')?.locked, isFalse);

    await Hive.box(DropLocalDataSource.boxName).close();
    await Hive.openBox(DropLocalDataSource.boxName);
    local = DropLocalDataSource();
    repository = DropRepositoryImpl(cloud, local);
    cloud.readError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );
    expect((await repository.getDrops(uid: 'user-a')).single.locked, isTrue);
    expect(local.getPendingLocks('user-a')['drop-a'], isTrue);

    cloud.readError = null;
    cloud.lockError = null;
    expect((await repository.getDrops(uid: 'user-a')).single.locked, isTrue);
    expect(cloud.find('user-a', 'drop-a')?.locked, isTrue);
    expect(local.getPendingLocks('user-a'), isEmpty);
  });

  test('Rejected lock write restores the previous state', () async {
    cloud.seed(
      'user-a',
      const MemoryDropModel(
        id: 'drop-a',
        title: 'Memory',
        message: 'Private text',
        location: 'Almaty',
        locked: false,
      ),
    );
    final original = (await repository.getDrops(uid: 'user-a')).single;
    cloud.lockError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );
    await expectLater(
      repository.updateLocked(uid: 'user-a', drop: original, locked: true),
      throwsA(isA<FirebaseException>()),
    );
    expect(local.getCachedDrops('user-a').single.locked, isFalse);
    expect(local.getPendingLocks('user-a'), isEmpty);
    expect(cloud.find('user-a', 'drop-a')?.message, 'Private text');
  });

  test(
    'Matching server value clears pending without a duplicate write',
    () async {
      final countingCloud = _CountingCloud();
      cloud = countingCloud;
      repository = DropRepositoryImpl(cloud, local);
      cloud.seed(
        'user-a',
        const MemoryDropModel(
          id: 'drop-a',
          title: 'Memory',
          location: 'A',
          isFavorite: true,
        ),
      );
      await local.queueFavorite('user-a', 'drop-a', true);

      final drops = await repository.getDrops(uid: 'user-a');
      expect(drops.single.isFavorite, isTrue);
      expect(local.getPendingFavorites('user-a'), isEmpty);
      expect(countingCloud.favoriteWrites, 0);
    },
  );

  test(
    'Offline favorite is queued and uploaded on the next online read',
    () async {
      final countingCloud = _CountingCloud();
      cloud = countingCloud;
      repository = DropRepositoryImpl(cloud, local);
      cloud.seed(
        'user-a',
        const MemoryDropModel(
          id: 'drop-a',
          title: 'Memory',
          location: 'Almaty',
          locked: false,
          isFavorite: false,
        ),
      );
      final drop = (await repository.getDrops(uid: 'user-a')).single;
      cloud.favoriteError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );

      final updated = await repository.updateFavorite(
        uid: 'user-a',
        drop: drop,
        isFavorite: true,
      );
      expect(updated.isFavorite, isTrue);
      expect(local.getCachedDrops('user-a').single.isFavorite, isTrue);
      expect(local.getPendingFavorites('user-a')['drop-a'], isTrue);
      expect(cloud.find('user-a', 'drop-a')?.isFavorite, isFalse);

      final failedRetry = await repository.getDrops(uid: 'user-a');
      expect(failedRetry.single.isFavorite, isTrue);
      expect(local.getPendingFavorites('user-a')['drop-a'], isTrue);
      expect(countingCloud.favoriteWrites, 2);

      await Hive.box(DropLocalDataSource.boxName).close();
      await Hive.openBox(DropLocalDataSource.boxName);
      local = DropLocalDataSource();
      repository = DropRepositoryImpl(cloud, local);
      cloud.readError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
      final restartedOffline = await repository.getDrops(uid: 'user-a');
      expect(restartedOffline.single.isFavorite, isTrue);
      expect(local.getPendingFavorites('user-a')['drop-a'], isTrue);
      expect(countingCloud.favoriteWrites, 2);

      cloud.readError = null;
      cloud.favoriteError = null;
      final synced = await repository.getDrops(uid: 'user-a');
      expect(synced.single.isFavorite, isTrue);
      expect(cloud.find('user-a', 'drop-a')?.isFavorite, isTrue);
      expect(local.getPendingFavorites('user-a'), isEmpty);
      expect(countingCloud.favoriteWrites, 3);

      await repository.getDrops(uid: 'user-a');
      expect(countingCloud.favoriteWrites, 3);
    },
  );

  test('Pending favorite wins over stale cache after restart', () async {
    cloud.seed(
      'user-a',
      const MemoryDropModel(id: 'drop-a', title: 'Memory', location: 'A'),
    );
    final drop = (await repository.getDrops(uid: 'user-a')).single;
    cloud.favoriteError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );
    await repository.updateFavorite(
      uid: 'user-a',
      drop: drop,
      isFavorite: true,
    );
    // Simulate an interruption after the pending write but before cache update.
    await local.saveDrops('user-a', [MemoryDropModel.fromEntity(drop)]);
    await Hive.box(DropLocalDataSource.boxName).close();
    await Hive.openBox(DropLocalDataSource.boxName);
    local = DropLocalDataSource();
    repository = DropRepositoryImpl(cloud, local);
    cloud.readError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );

    expect(local.getCachedDrops('user-a').single.isFavorite, isFalse);
    expect(
      (await repository.getDrops(uid: 'user-a')).single.isFavorite,
      isTrue,
    );
    expect(local.getPendingFavorites('user-a')['drop-a'], isTrue);
  });

  test('A Firestore write waiting offline does not block Hive queue', () async {
    final hangingCloud = _HangingCloud();
    cloud = hangingCloud;
    repository = DropRepositoryImpl(
      cloud,
      local,
      remoteTimeout: const Duration(milliseconds: 50),
    );
    cloud.seed(
      'user-a',
      const MemoryDropModel(
        id: 'drop-a',
        title: 'Memory',
        location: 'A',
        isFavorite: false,
      ),
    );
    final drop = (await repository.getDrops(uid: 'user-a')).single;

    final update = repository.updateFavorite(
      uid: 'user-a',
      drop: drop,
      isFavorite: true,
    );
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(local.getCachedDrops('user-a').single.isFavorite, isTrue);
    expect(local.getPendingFavorites('user-a')['drop-a'], isTrue);
    expect((await update).isFavorite, isTrue);
    expect(cloud.find('user-a', 'drop-a')?.isFavorite, isFalse);

    final failedRetry = await repository.getDrops(uid: 'user-a');
    expect(failedRetry.single.isFavorite, isTrue);
    expect(local.getPendingFavorites('user-a')['drop-a'], isTrue);
    expect(hangingCloud.favoriteWrites, 2);
  });

  test('Rejected online favorite restores local value', () async {
    cloud.seed(
      'user-a',
      const MemoryDropModel(id: 'drop-a', title: 'Memory', location: 'A'),
    );
    final drop = (await repository.getDrops(uid: 'user-a')).single;
    cloud.favoriteError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );

    await expectLater(
      repository.updateFavorite(uid: 'user-a', drop: drop, isFavorite: true),
      throwsA(isA<FirebaseException>()),
    );
    expect(local.getCachedDrops('user-a').single.isFavorite, isFalse);
    expect(local.getPendingFavorites('user-a'), isEmpty);
  });

  test('Non-network retry error leaves the pending operation intact', () async {
    cloud.seed(
      'user-a',
      const MemoryDropModel(id: 'drop-a', title: 'Memory', location: 'A'),
    );
    final drop = (await repository.getDrops(uid: 'user-a')).single;
    cloud.favoriteError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'unavailable',
    );
    await repository.updateFavorite(
      uid: 'user-a',
      drop: drop,
      isFavorite: true,
    );
    cloud.favoriteError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );

    await expectLater(
      repository.getDrops(uid: 'user-a'),
      throwsA(isA<FirebaseException>()),
    );
    expect(local.getPendingFavorites('user-a')['drop-a'], isTrue);
    expect(local.getCachedDrops('user-a').single.isFavorite, isTrue);
  });

  test('Permission errors do not reveal cached data', () async {
    cloud.seed(
      'user-a',
      const MemoryDropModel(id: 'drop-a', title: 'Private A', location: 'A'),
    );
    await repository.getDrops(uid: 'user-a');
    cloud.readError = FirebaseException(
      plugin: 'cloud_firestore',
      code: 'permission-denied',
    );
    await expectLater(
      repository.getDrops(uid: 'user-a'),
      throwsA(isA<FirebaseException>()),
    );
  });
}
