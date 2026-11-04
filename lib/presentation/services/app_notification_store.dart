import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum AppNotificationKind { created, favoritePending, favoriteSynced }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.dropId,
    required this.dropTitle,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final AppNotificationKind kind;
  final String dropId;
  final String dropTitle;
  final DateTime createdAt;
  final bool isRead;

  AppNotification copyWith({
    AppNotificationKind? kind,
    DateTime? createdAt,
    bool? isRead,
  }) => AppNotification(
    id: id,
    kind: kind ?? this.kind,
    dropId: dropId,
    dropTitle: dropTitle,
    createdAt: createdAt ?? this.createdAt,
    isRead: isRead ?? this.isRead,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'kind': kind.name,
    'dropId': dropId,
    'dropTitle': dropTitle,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
  };

  static AppNotification? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final dropId = value['dropId'];
    final title = value['dropTitle'];
    final date = DateTime.tryParse(value['createdAt']?.toString() ?? '');
    final kindName = value['kind'];
    if (id is! String ||
        dropId is! String ||
        title is! String ||
        date == null) {
      return null;
    }
    final kind = AppNotificationKind.values.where(
      (item) => item.name == kindName,
    );
    if (kind.isEmpty) return null;
    return AppNotification(
      id: id,
      kind: kind.first,
      dropId: dropId,
      dropTitle: title,
      createdAt: date,
      isRead: value['isRead'] == true,
    );
  }
}

class AppNotificationStore {
  static const _enabledKey = 'in_app_notifications_enabled';
  static const _listPrefix = 'in_app_notifications_';

  String _key(String uid) => '$_listPrefix$uid';

  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true;
  }

  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
  }

  Future<List<AppNotification>> load(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(uid));
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .map(AppNotification.fromJson)
          .whereType<AppNotification>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(String uid, List<AppNotification> notifications) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(uid),
      jsonEncode(notifications.take(100).map((item) => item.toJson()).toList()),
    );
  }

  Future<void> addCreated(String uid, String dropId, String title) async {
    if (!await isEnabled()) return;
    final items = await load(uid);
    await _save(uid, [
      AppNotification(
        id: 'created:$dropId',
        kind: AppNotificationKind.created,
        dropId: dropId,
        dropTitle: title,
        createdAt: DateTime.now(),
        isRead: false,
      ),
      ...items.where((item) => item.id != 'created:$dropId'),
    ]);
  }

  Future<void> favoritePending(String uid, String dropId, String title) async {
    if (!await isEnabled()) return;
    final items = await load(uid);
    await _save(uid, [
      AppNotification(
        id: 'favorite:$dropId',
        kind: AppNotificationKind.favoritePending,
        dropId: dropId,
        dropTitle: title,
        createdAt: DateTime.now(),
        isRead: false,
      ),
      ...items.where((item) => item.id != 'favorite:$dropId'),
    ]);
  }

  Future<void> favoriteSynced(String uid, String dropId) async {
    final items = await load(uid);
    final index = items.indexWhere(
      (item) =>
          item.id == 'favorite:$dropId' &&
          item.kind == AppNotificationKind.favoritePending,
    );
    if (index < 0) return;
    final updated = items[index].copyWith(
      kind: AppNotificationKind.favoriteSynced,
      createdAt: DateTime.now(),
      isRead: false,
    );
    await _save(uid, [
      updated,
      ...items.where((item) => item.id != updated.id),
    ]);
  }

  Future<void> markAllRead(String uid) async {
    final items = await load(uid);
    await _save(uid, [for (final item in items) item.copyWith(isRead: true)]);
  }

  Future<void> markRead(String uid, String id) async {
    final items = await load(uid);
    await _save(uid, [
      for (final item in items)
        item.id == id ? item.copyWith(isRead: true) : item,
    ]);
  }

  Future<void> clear(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(uid));
  }
}
