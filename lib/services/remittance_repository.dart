import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/models/remittance_entry.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// রেমিট্যান্স: লোকাল ক্যাশ + (সম্ভব হলে) Firestore।
class RemittanceRepository extends ChangeNotifier {
  RemittanceRepository() {
    try {
      if (Firebase.apps.isNotEmpty) {
        FirebaseAuth.instance.authStateChanges().listen((_) {
          Future.microtask(reloadForUserChange);
        });
      }
    } catch (_) {}
    Future.microtask(_bootstrap);
  }

  static String? _uid() {
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  static String _prefsKey() => 'pb_remittances_v1_${_uid() ?? 'guest'}';

  final List<RemittanceEntry> _items = [];
  List<RemittanceEntry> get items => List.unmodifiable(_items);

  Future<void> _bootstrap() async {
    await _loadLocal();
    await refreshFromCloudIfPossible();
    notifyListeners();
  }

  Future<void> reloadForUserChange() async {
    _items.clear();
    await _loadLocal();
    await refreshFromCloudIfPossible();
    notifyListeners();
  }

  Future<void> _loadLocal() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_prefsKey());
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _items
        ..clear()
        ..addAll(list.map((e) => RemittanceEntry.fromJson(Map<String, dynamic>.from(e as Map))));
      _items.sort((a, b) => b.sentAt.compareTo(a.sentAt));
    } catch (_) {}
  }

  Future<void> _saveLocal() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefsKey(), jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  /// চলতি বাংলা মাসের যোগফল (সরল: ক্যালেন্ডার মাস)।
  double sumCurrentCalendarMonthBdt() {
    final now = DateTime.now();
    return _items
        .where((e) => e.sentAt.year == now.year && e.sentAt.month == now.month)
        .fold<double>(0, (s, e) => s + e.amountBdt);
  }

  double grandTotalBdt() => _items.fold<double>(0, (s, e) => s + e.amountBdt);

  Future<void> refreshFromCloudIfPossible() async {
    if (!FirebaseBootstrap.instance.isReady || Firebase.apps.isEmpty) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).collection('remittances').get();
      for (final d in snap.docs) {
        final m = d.data();
        m['id'] = d.id;
        final e = RemittanceEntry.fromJson(Map<String, dynamic>.from(m));
        if (!_items.any((x) => x.id == e.id)) {
          _items.add(e);
        }
      }
      _items.sort((a, b) => b.sentAt.compareTo(a.sentAt));
      await _saveLocal();
      notifyListeners();
    } catch (e) {
      debugPrint('RemittanceRepository cloud: $e');
    }
  }

  Future<void> addEntry({
    required double amountBdt,
    DateTime? sentAt,
    String? note,
    String? exchangeNote,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final e = RemittanceEntry(
      id: id,
      amountBdt: amountBdt,
      sentAt: sentAt ?? DateTime.now(),
      note: note,
      exchangeNote: exchangeNote,
    );
    _items.insert(0, e);
    await _saveLocal();
    notifyListeners();

    if (FirebaseBootstrap.instance.isReady && Firebase.apps.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('remittances')
              .doc(id)
              .set(e.toJson());
        } catch (err) {
          debugPrint('RemittanceRepository write: $err');
        }
      }
    }
  }
}
