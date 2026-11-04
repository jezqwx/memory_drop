import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_providers.dart';
import '../services/app_notification_store.dart';
import '../widgets/settings_page_layout.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final uid = ref.watch(authStateProvider).value?.uid;
    final enabled = ref.watch(appNotificationsEnabledProvider);
    final notifications = uid == null
        ? null
        : ref.watch(appNotificationsProvider(uid));
    final items = notifications?.value ?? const <AppNotification>[];
    final unread = items.where((item) => !item.isRead).length;
    final store = ref.read(appNotificationStoreProvider);

    return SettingsPageLayout(
      title: strings.notifications,
      children: [
        Text(
          strings.notificationsIntro,
          style: TextStyle(color: SettingsColors.muted(context), height: 1.45),
        ),
        const SizedBox(height: 18),
        Material(
          color: SettingsColors.card(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: SettingsColors.border(context)),
          ),
          child: SwitchListTile.adaptive(
            key: const Key('notifications_enabled'),
            title: Text(strings.notificationsEnabled),
            subtitle: Text(strings.notificationsEnabledDescription),
            value: enabled.value ?? true,
            onChanged: enabled.isLoading
                ? null
                : (value) async {
                    await store.setEnabled(value);
                    ref.invalidate(appNotificationsEnabledProvider);
                  },
          ),
        ),
        const SizedBox(height: 22),
        if (uid == null)
          Text(strings.notificationsSignIn)
        else ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.notificationsHistory,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (unread > 0)
                TextButton(
                  key: const Key('notifications_mark_read'),
                  onPressed: () async {
                    await store.markAllRead(uid);
                    ref.invalidate(appNotificationsProvider(uid));
                  },
                  child: Text(strings.notificationsMarkRead),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (notifications?.isLoading == true)
            const Center(child: CircularProgressIndicator())
          else if (notifications?.hasError == true)
            Text(strings.notificationsLoadError)
          else if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: SettingsColors.card(context),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                strings.notificationsEmpty,
                style: TextStyle(color: SettingsColors.muted(context)),
              ),
            )
          else ...[
            for (final item in items) ...[
              _NotificationCard(
                item: item,
                onTap: () async {
                  await store.markRead(uid, item.id);
                  ref.invalidate(appNotificationsProvider(uid));
                  if (context.mounted) context.push('/drops/${item.dropId}');
                },
              ),
              const SizedBox(height: 10),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('notifications_clear'),
                onPressed: () async {
                  await store.clear(uid);
                  ref.invalidate(appNotificationsProvider(uid));
                },
                child: Text(strings.notificationsClear),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final (icon, title, description) = switch (item.kind) {
      AppNotificationKind.created => (
        Icons.auto_awesome_rounded,
        strings.notificationCreated,
        strings.notificationCreatedBody,
      ),
      AppNotificationKind.favoritePending => (
        Icons.cloud_off_outlined,
        strings.notificationFavoritePending,
        strings.notificationFavoritePendingBody,
      ),
      AppNotificationKind.favoriteSynced => (
        Icons.cloud_done_outlined,
        strings.notificationFavoriteSynced,
        strings.notificationFavoriteSyncedBody,
      ),
    };
    final time = DateFormat.yMd(Localizations.localeOf(context).languageCode)
        .add_Hm()
        .format(item.createdAt);
    return Material(
      color: SettingsColors.card(context),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: SettingsColors.border(context)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: SettingsColors.accent, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (!item.isRead)
                          const CircleAvatar(
                            radius: 4,
                            backgroundColor: SettingsColors.accent,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.dropTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: TextStyle(
                        color: SettingsColors.muted(context),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      time,
                      style: TextStyle(
                        color: SettingsColors.muted(context),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
