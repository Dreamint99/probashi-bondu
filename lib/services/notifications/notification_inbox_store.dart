import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:probashi_bondu/services/notifications/smart_notification_models.dart';

/// ইনবক্স ইতিহাস — পড়া/না পড়া ও গ্রুপিং UI-র জন্য।
class NotificationInboxStore extends ChangeNotifier {
  NotificationInboxStore() {
    _load();
  }

  static const _kJson = 'pb_notification_inbox_v1';

  final List<NotificationInboxItem> _items = [];
  bool _ready = false;

  List<NotificationInboxItem> get items => List.unmodifiable(_items);
  bool get isReady => _ready;

  int get unreadCount => _items.where((e) => !e.read).length;

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_kJson);
    _items.clear();
    if (s != null && s.isNotEmpty) {
      try {
        final list = jsonDecode(s) as List<dynamic>;
        for (final e in list) {
          final item = NotificationInboxItem.fromJson(e as Map<String, dynamic>);
          if (item != null) _items.add(item);
        }
      } catch (_) {}
    }
    _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _trimOld();
    _ready = true;
    notifyListeners();
  }

  void _trimOld() {
    final cutoff = DateTime.now().subtract(const Duration(days: 45));
    _items.removeWhere((e) => e.createdAt.isBefore(cutoff));
    while (_items.length > 100) {
      _items.removeLast();
    }
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kJson, jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  Future<void> upsert(NotificationInboxItem item) async {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i >= 0) {
      _items[i] = item;
    } else {
      _items.insert(0, item);
    }
    _trimOld();
    await _persist();
    notifyListeners();
  }

  Future<void> markRead(String id) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(read: true);
    await _persist();
    notifyListeners();
  }

  Future<void> markAllRead() async {
    for (var j = 0; j < _items.length; j++) {
      _items[j] = _items[j].copyWith(read: true);
    }
    await _persist();
    notifyListeners();
  }
}
