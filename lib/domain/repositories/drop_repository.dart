import 'dart:typed_data';

import '../entities/memory_drop.dart';

abstract class DropRepository {
  Future<List<MemoryDrop>> getDrops({required String uid});

  Future<MemoryDrop> createDrop({
    required String uid,
    required String title,
    required String message,
    required String location,
    double? latitude,
    double? longitude,
    Uint8List? photoBytes,
  });

  Future<MemoryDrop> updateFavorite({
    required String uid,
    required MemoryDrop drop,
    required bool isFavorite,
  });

  Future<MemoryDrop> updateLocked({
    required String uid,
    required MemoryDrop drop,
    required bool locked,
  });
}
