import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/models/loan_ledger_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ধার / পাওনা-দেনা হিসাব।
class LoanLedgerRepository extends ChangeNotifier {
  LoanLedgerRepository() {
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

  static String _prefsKey() => 'pb_loan_ledger_v1_${_uid() ?? 'guest'}';

  final List<LoanLedgerEntry> _items = [];
  List<LoanLedgerEntry> get items => List.unmodifiable(_items);

  List<LoanLedgerEntry> get receivables => _items.where((e) => e.iAmLender && !e.isSettled).toList();
  List<LoanLedgerEntry> get payables => _items.where((e) => !e.iAmLender && !e.isSettled).toList();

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
        ..addAll(list.map((e) => LoanLedgerEntry.fromJson(Map<String, dynamic>.from(e as Map))));
      _items.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    } catch (_) {}
  }

  Future<void> _saveLocal() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefsKey(), jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  Future<void> addEntry({
    required String personName,
    required bool iAmLender,
    required double principalBdt,
    String? note,
    DateTime? startedAt,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    _items.insert(
      0,
      LoanLedgerEntry(
        id: id,
        personName: personName.trim(),
        iAmLender: iAmLender,
        principalBdt: principalBdt,
        repaidBdt: 0,
        note: note,
        startedAt: startedAt ?? DateTime.now(),
      ),
    );
    await _saveLocal();
    notifyListeners();
  }

  Future<void> addRepayment(String id, double amount) async {
    if (amount <= 0) return;
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final e = _items[i];
    final newRepaid = (e.repaidBdt + amount).clamp(0.0, e.principalBdt).toDouble();
    _items[i] = LoanLedgerEntry(
      id: e.id,
      personName: e.personName,
      iAmLender: e.iAmLender,
      principalBdt: e.principalBdt,
      repaidBdt: newRepaid,
      note: e.note,
      startedAt: e.startedAt,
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
