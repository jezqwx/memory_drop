import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_notification_store.dart';

final appNotificationStoreProvider = Provider<AppNotificationStore>(
  (ref) => AppNotificationStore(),
);

final appNotificationsEnabledProvider = FutureProvider<bool>(
  (ref) => ref.watch(appNotificationStoreProvider).isEnabled(),
);

final appNotificationsProvider =
    FutureProvider.family<List<AppNotification>, String>(
      (ref, uid) => ref.watch(appNotificationStoreProvider).load(uid),
    );
