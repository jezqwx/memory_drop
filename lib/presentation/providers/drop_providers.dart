import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/drop_cloud_data_source.dart';
import '../../data/datasources/drop_firestore_data_source.dart';
import '../../data/local/drop_local_data_source.dart';
import '../../data/repositories/drop_repository_impl.dart';
import '../../domain/entities/memory_drop.dart';
import '../../domain/repositories/drop_repository.dart';
import 'auth_provider.dart';

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final dropCloudDataSourceProvider = Provider<DropCloudDataSource>(
  (ref) => DropFirestoreDataSource(ref.watch(firestoreProvider)),
);

final dropLocalDataSourceProvider = Provider<DropLocalDataSource>(
  (ref) => DropLocalDataSource(),
);

final dropRepositoryProvider = Provider<DropRepository>(
  (ref) => DropRepositoryImpl(
    ref.watch(dropCloudDataSourceProvider),
    ref.watch(dropLocalDataSourceProvider),
  ),
);

class DropsNotifier extends AsyncNotifier<List<MemoryDrop>> {
  DropRepository get _repository => ref.read(dropRepositoryProvider);
  String? get _uid => ref.read(authStateProvider).value?.uid;

  @override
  Future<List<MemoryDrop>> build() async {
    final auth = ref.watch(authStateProvider);
    if (auth.isLoading) return [];
    if (auth.hasError) throw auth.error!;
    final uid = auth.value?.uid;
    if (uid == null) return [];
    return _repository.getDrops(uid: uid);
  }

  Future<void> refreshDrops() async {
    final uid = _uid;
    if (uid == null) {
      state = const AsyncData([]);
      return;
    }
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => _repository.getDrops(uid: uid));
    if (_uid == uid) state = result;
  }

  Future<MemoryDrop> createDrop({
    required String title,
    required String message,
    required String location,
  }) async {
    final uid = _uid;
    if (uid == null) throw StateError('Authentication required');
    final drop = await _repository.createDrop(
      uid: uid,
      title: title,
      message: message,
      location: location,
    );
    if (_uid == uid) {
      ref.invalidateSelf();
    }
    return drop;
  }

  Future<bool> toggleFavorite(MemoryDrop drop) async {
    final uid = _uid;
    final currentList = state.value;
    if (uid == null || currentList == null) return false;

    final isFavorite = !drop.isFavorite;
    final optimisticList = currentList.map((item) {
      return item.id == drop.id ? item.copyWith(isFavorite: isFavorite) : item;
    }).toList();
    state = AsyncData(optimisticList);

    try {
      final updated = await _repository.updateFavorite(
        uid: uid,
        drop: drop,
        isFavorite: isFavorite,
      );
      if (_uid != uid) return false;
      state = AsyncData([
        for (final item in optimisticList)
          if (item.id == updated.id) updated else item,
      ]);
      return true;
    } catch (_) {
      if (_uid == uid) state = AsyncData(currentList);
      return false;
    }
  }
}

final dropsProvider = AsyncNotifierProvider<DropsNotifier, List<MemoryDrop>>(
  DropsNotifier.new,
);
