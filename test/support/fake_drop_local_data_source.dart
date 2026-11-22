import 'package:memory_drop/data/local/drop_local_data_source.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';

class FakeDropLocalDataSource extends DropLocalDataSource {
  final Map<String, List<MemoryDropModel>> _cache = {};
  final Map<String, Map<String, bool>> _pending = {};
  final Map<String, Map<String, bool>> _pendingLocks = {};

  @override
  bool hasCache(String uid) => _cache.containsKey(uid);

  @override
  List<MemoryDropModel> getCachedDrops(String uid) => [...?_cache[uid]];

  @override
  Future<void> saveDrops(String uid, List<MemoryDropModel> drops) async {
    _cache[uid] = [...drops];
  }

  @override
  Map<String, bool> getPendingFavorites(String uid) => {...?_pending[uid]};

  @override
  Future<void> queueFavorite(String uid, String id, bool isFavorite) async {
    _pending.putIfAbsent(uid, () => {})[id] = isFavorite;
  }

  @override
  Future<void> removePendingFavorite(String uid, String id) async {
    _pending[uid]?.remove(id);
  }

  @override
  Map<String, bool> getPendingLocks(String uid) => {...?_pendingLocks[uid]};

  @override
  Future<void> queueLock(String uid, String id, bool locked) async {
    _pendingLocks.putIfAbsent(uid, () => {})[id] = locked;
  }

  @override
  Future<void> removePendingLock(String uid, String id) async {
    _pendingLocks[uid]?.remove(id);
  }

  @override
  Future<void> clearCache(String uid) async {
    _cache.remove(uid);
    _pending.remove(uid);
    _pendingLocks.remove(uid);
  }
}
