import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/models/savings_goal_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// সরল সঞ্চয় লক্ষ্য।
class SavingsGoalRepository extends ChangeNotifier {
  SavingsGoalRepository() {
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

  static String _prefsKey() => 'pb_savings_goals_v1_${_uid() ?? 'guest'}';

  final List<SavingsGoalEntry> _items = [];
  List<SavingsGoalEntry> get items => List.unmodifiable(_items);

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
        ..addAll(list.map((e) => SavingsGoalEntry.fromJson(Map<String, dynamic>.from(e as Map))));
    } catch (_) {}
  }

  Future<void> _saveLocal() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefsKey(), jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  Future<void> addGoal({
    required String titleBn,
    required double targetBdt,
    double savedBdt = 0,
    String? note,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _items.add(
      SavingsGoalEntry(
        id: id,
        titleBn: titleBn,
        targetBdt: targetBdt,
        savedBdt: savedBdt,
        note: note,
      ),
    );
    await _saveLocal();
    notifyListeners();
  }

  Future<void> updateSaved(String id, double savedBdt) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final e = _items[i];
    _items[i] = SavingsGoalEntry(
      id: e.id,
      titleBn: e.titleBn,
      targetBdt: e.targetBdt,
      savedBdt: savedBdt.clamp(0, e.targetBdt * 2),
      note: e.note,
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
