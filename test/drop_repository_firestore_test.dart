import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:memory_drop/data/local/drop_local_data_source.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';
import 'package:memory_drop/data/repositories/drop_repository_impl.dart';

import 'support/fake_drop_cloud_data_source.dart';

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

  test(
    'Offline favorite is queued and uploaded on the next online read',
    () async {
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

      await Hive.box(DropLocalDataSource.boxName).close();
      await Hive.openBox(DropLocalDataSource.boxName);
      local = DropLocalDataSource();
      repository = DropRepositoryImpl(cloud, local);
      cloud.favoriteError = null;
      final synced = await repository.getDrops(uid: 'user-a');
      expect(synced.single.isFavorite, isTrue);
      expect(cloud.find('user-a', 'drop-a')?.isFavorite, isTrue);
      expect(local.getPendingFavorites('user-a'), isEmpty);
    },
  );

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
