import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:memory_drop/data/local/drop_local_data_source.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';
import 'package:memory_drop/data/repositories/drop_repository_impl.dart';

import 'support/fake_drop_cloud_data_source.dart';
import 'support/fake_drop_local_data_source.dart';

void main() {
  test('Photo bytes persist in the owner Hive cache after reopening', () async {
    final directory = await Directory.systemTemp.createTemp(
      'memory_drop_photo_',
    );
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });
    Hive.init(directory.path);
    await Hive.openBox(DropLocalDataSource.boxName);
    final source = DropLocalDataSource();
    final photo = Uint8List.fromList([7, 8, 9]);
    await source.saveDrops('owner', [
      MemoryDropModel(
        id: 'one',
        title: 'Moment',
        location: 'Almaty',
        localPhotoBase64: base64Encode(photo),
      ),
    ]);
    await Hive.close();
    Hive.init(directory.path);
    await Hive.openBox(DropLocalDataSource.boxName);
    expect(
      DropLocalDataSource()
          .getCachedDrops('owner')
          .single
          .toEntity()
          .photoBytes,
      photo,
    );
    expect(DropLocalDataSource().getCachedDrops('other'), isEmpty);
  });

  test(
    'Local photo survives refresh and favorite changes for its owner',
    () async {
      final cloud = FakeDropCloudDataSource();
      final local = FakeDropLocalDataSource();
      final repository = DropRepositoryImpl(cloud, local);
      final bytes = Uint8List.fromList([1, 2, 3, 4]);

      final created = await repository.createDrop(
        uid: 'owner',
        title: 'Moment',
        message: 'Message',
        location: 'Almaty',
        photoBytes: bytes,
      );
      expect(created.photoBytes, bytes);
      expect(
        cloud
            .find('owner', created.id)!
            .toJson()
            .containsKey('localPhotoBase64'),
        isTrue,
      );
      expect(cloud.find('owner', created.id)!.localPhotoBase64, isNull);

      final reloaded = (await repository.getDrops(uid: 'owner')).single;
      expect(reloaded.photoBytes, bytes);
      await repository.updateFavorite(
        uid: 'owner',
        drop: reloaded,
        isFavorite: true,
      );
      expect(
        (await repository.getDrops(uid: 'owner')).single.photoBytes,
        bytes,
      );
      expect(await repository.getDrops(uid: 'other'), isEmpty);
    },
  );
}
