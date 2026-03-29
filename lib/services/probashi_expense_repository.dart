import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/models/probashi_expense_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// হালকা খরচ ট্র্যাকিং (লোকাল)।
class ProbashiExpenseRepository extends ChangeNotifier {
  ProbashiExpenseRepository() {
    try {
      if (Firebase.apps.isNotEmpty) {
        FirebaseAuth.instance.authStateChanges().listen((_) {
          Future.microtask(_reload);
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

  static String _prefsKey() => 'pb_probashi_expenses_v1_${_uid() ?? 'guest'}';

  final List<ProbashiExpenseEntry> _items = [];
  List<ProbashiExpenseEntry> get items => List.unmodifiable(_items);

  Future<void> _bootstrap() async {
    await _loadLocal();
    notifyListeners();
  }

  Future<void> _reload() async {
    _items.clear();
    await _loadLocal();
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
        ..addAll(list.map((e) => ProbashiExpenseEntry.fromJson(Map<String, dynamic>.from(e as Map))));
      _items.sort((a, b) => b.date.compareTo(a.date));
    } catch (_) {}
  }

  Future<void> _saveLocal() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefsKey(), jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  double sumForMonth(DateTime month) {
    return _items
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .fold<double>(0, (s, e) => s + e.amount);
  }

  Future<void> add({
    required double amount,
    required String categoryBn,
    required DateTime date,
    String? note,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _items.insert(
      0,
      ProbashiExpenseEntry(
        id: id,
        amount: amount,
        categoryBn: categoryBn,
        date: date,
        note: note,
      ),
    );
    await _saveLocal();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    _items.removeWhere((e) => e.id == id);
    await _saveLocal();
    notifyListeners();
  }
}
