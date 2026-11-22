import 'package:memory_drop/data/datasources/drop_cloud_data_source.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';

class FakeDropCloudDataSource implements DropCloudDataSource {
  final Map<String, Map<String, MemoryDropModel>> _dropsByUid = {};
  int _nextId = 1;
  Object? readError;
  Object? createError;
  Object? favoriteError;
  Object? lockError;

  void seed(String uid, MemoryDropModel drop) {
    _dropsByUid.putIfAbsent(uid, () => {})[drop.id!] = drop;
  }

  MemoryDropModel? find(String uid, String id) => _dropsByUid[uid]?[id];

  @override
  Future<List<MemoryDropModel>> getDrops(String uid) async {
    if (readError case final error?) throw error;
    return _dropsByUid[uid]?.values.toList() ?? [];
  }

  @override
  Future<void> ensureOnline(String uid) async {
    if (readError case final error?) throw error;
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
    if (createError case final error?) throw error;
    final drop = MemoryDropModel(
      id: 'drop-${_nextId++}',
      title: title,
      message: message,
      location: location,
      latitude: latitude,
      longitude: longitude,
      locked: false,
      isFavorite: false,
      createdAt: DateTime.utc(2026, 10, 20),
    );
    seed(uid, drop);
    return drop;
  }

  @override
  Future<void> updateFavorite({
    required String uid,
    required String id,
    required bool isFavorite,
  }) async {
    if (favoriteError case final error?) throw error;
    final drop = _dropsByUid[uid]?[id];
    if (drop == null) throw StateError('Drop not found');
    _dropsByUid[uid]![id] = MemoryDropModel(
      id: drop.id,
      title: drop.title,
      message: drop.message,
      location: drop.location,
      locked: drop.locked,
      isFavorite: isFavorite,
      createdAt: drop.createdAt,
      latitude: drop.latitude,
      longitude: drop.longitude,
    );
  }

  @override
  Future<void> updateLocked({
    required String uid,
    required String id,
    required bool locked,
  }) async {
    if (lockError case final error?) throw error;
    final drop = _dropsByUid[uid]?[id];
    if (drop == null) throw StateError('Drop not found');
    _dropsByUid[uid]![id] = MemoryDropModel(
      id: drop.id,
      title: drop.title,
      message: drop.message,
      location: drop.location,
      locked: locked,
      isFavorite: drop.isFavorite,
      createdAt: drop.createdAt,
      latitude: drop.latitude,
      longitude: drop.longitude,
    );
  }
}
