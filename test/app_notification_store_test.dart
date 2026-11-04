import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/presentation/services/app_notification_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'notifications persist by user and offline favorite changes sync',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppNotificationStore();

      expect(await store.isEnabled(), true);
      await store.addCreated('alice', 'drop-1', 'Lake');
      await store.favoritePending('alice', 'drop-1', 'Lake');
      expect(await store.load('bob'), isEmpty);

      final restartedStore = AppNotificationStore();
      final beforeSync = await restartedStore.load('alice');
      expect(beforeSync.length, 2);
      expect(beforeSync.first.kind, AppNotificationKind.favoritePending);
      expect(beforeSync.first.isRead, false);

      await restartedStore.favoriteSynced('alice', 'drop-1');
      await restartedStore.favoriteSynced('alice', 'drop-1');
      final afterSync = await store.load('alice');
      expect(afterSync.length, 2);
      expect(afterSync.first.kind, AppNotificationKind.favoriteSynced);

      await store.markRead('alice', afterSync.first.id);
      expect((await store.load('alice')).first.isRead, true);
      await store.markAllRead('alice');
      expect((await store.load('alice')).every((item) => item.isRead), true);

      await store.setEnabled(false);
      await store.addCreated('alice', 'drop-2', 'Hidden');
      await store.favoritePending('alice', 'drop-2', 'Hidden');
      expect((await store.load('alice')).length, 2);

      await store.clear('alice');
      expect(await store.load('alice'), isEmpty);
      expect(await store.load('bob'), isEmpty);
    },
  );
}
