import 'package:hive/hive.dart';

import '../models/memory_drop_model.dart';

class DropLocalDataSource {
  static const String boxName = 'drops_cache';

  Box get _box => Hive.box(boxName);

  String _dropsKey(String uid) => 'drops_$uid';
  String _pendingFavoritesKey(String uid) => 'pending_favorites_$uid';
  String _pendingLocksKey(String uid) => 'pending_locks_$uid';

  bool hasCache(String uid) => _box.containsKey(_dropsKey(uid));

  Future<void> saveDrops(String uid, List<MemoryDropModel> drops) async {
    await _box.put(_dropsKey(uid), drops.map((drop) => drop.toJson()).toList());
  }

  List<MemoryDropModel> getCachedDrops(String uid) {
    final cachedData = _box.get(_dropsKey(uid));
    if (cachedData == null) return [];

    return List<dynamic>.from(cachedData as List).map((item) {
      return MemoryDropModel.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Map<String, bool> getPendingFavorites(String uid) {
    final data = _box.get(_pendingFavoritesKey(uid));
    if (data is! Map) return {};
    return data.map((key, value) => MapEntry(key.toString(), value == true));
  }

  Future<void> queueFavorite(String uid, String id, bool isFavorite) async {
    final pending = getPendingFavorites(uid);
    pending[id] = isFavorite;
    await _box.put(_pendingFavoritesKey(uid), pending);
  }

  Future<void> removePendingFavorite(String uid, String id) async {
    final pending = getPendingFavorites(uid);
    pending.remove(id);
    await _box.put(_pendingFavoritesKey(uid), pending);
  }

  Map<String, bool> getPendingLocks(String uid) {
    final data = _box.get(_pendingLocksKey(uid));
    if (data is! Map) return {};
    return data.map((key, value) => MapEntry(key.toString(), value == true));
  }

  Future<void> queueLock(String uid, String id, bool locked) async {
    final pending = getPendingLocks(uid);
    pending[id] = locked;
    await _box.put(_pendingLocksKey(uid), pending);
  }

  Future<void> removePendingLock(String uid, String id) async {
    final pending = getPendingLocks(uid);
    pending.remove(id);
    await _box.put(_pendingLocksKey(uid), pending);
  }

  Future<void> clearCache(String uid) async {
    await _box.delete(_dropsKey(uid));
    await _box.delete(_pendingFavoritesKey(uid));
    await _box.delete(_pendingLocksKey(uid));
  }
}
