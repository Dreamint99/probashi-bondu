import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:probashi_bondu/models/embassy_record.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// দূতাবাস ডেটা: স্থানীয় JSON (অফলাইন) + ঐচ্ছিক Firestore মিল।
class EmbassyRepository extends ChangeNotifier {
  EmbassyRepository();

  static const _assetPath = 'assets/data/bd_embassies.json';
  static const _prefsKey = 'pb_embassies_cache_v1';
  static const _firestoreCollection = 'bd_embassies';

  List<EmbassyRecord> _all = [];
  bool _loaded = false;
  bool loading = false;
  String? errorBn;

  List<EmbassyRecord> get all => List.unmodifiable(_all);
  bool get isReady => _loaded;

  /// প্রথম কলে অ্যাসেট + ক্যাশ; পটভূমিতে Firestore।
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    loading = true;
    errorBn = null;
    notifyListeners();

    try {
      await _loadFromAsset();
      await _applyPrefsCache();
      _loaded = true;
      loading = false;
      notifyListeners();
      unawaited(_mergeFromFirestore());
    } catch (e, st) {
      debugPrint('EmbassyRepository.ensureLoaded: $e\n$st');
      errorBn = 'দূতাবাস তথ্য লোড করা যায়নি।';
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _loadFromAsset() async {
    final raw = await rootBundle.loadString(_assetPath);
    final list = jsonDecode(raw) as List<dynamic>;
    _all = list.map((e) => EmbassyRecord.fromJson(e as Map<String, dynamic>)).toList();
    _sort();
  }

  Future<void> _applyPrefsCache() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final s = sp.getString(_prefsKey);
      if (s == null || s.isEmpty) return;
      final list = jsonDecode(s) as List<dynamic>;
      final cached = list.map((e) => EmbassyRecord.fromJson(e as Map<String, dynamic>)).toList();
      if (cached.isEmpty) return;
      final byId = {for (final e in _all) e.id: e};
      for (final c in cached) {
        if (c.id.isNotEmpty) byId[c.id] = c;
      }
      _all = byId.values.toList();
      _sort();
    } catch (_) {}
  }

  Future<void> _savePrefsCache() async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString(_prefsKey, jsonEncode(_all.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> _mergeFromFirestore() async {
    if (!FirebaseBootstrap.instance.isReady) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection(_firestoreCollection)
          .get(const GetOptions(source: Source.serverAndCache));
      if (snap.docs.isEmpty) return;

      final byId = {for (final e in _all) e.id: e};
      for (final doc in snap.docs) {
        final m = Map<String, dynamic>.from(doc.data());
        m['id'] = (m['id'] as String?)?.trim().isNotEmpty == true ? m['id'] : doc.id;
        final r = EmbassyRecord.fromJson(m);
        if (r.id.isNotEmpty) byId[r.id] = r;
      }
      _all = byId.values.toList();
      _sort();
      await _savePrefsCache();
      notifyListeners();
    } catch (e, st) {
      debugPrint('EmbassyRepository Firestore: $e\n$st');
    }
  }

  void _sort() {
    _all.sort((a, b) {
      final c = a.countryBn.compareTo(b.countryBn);
      if (c != 0) return c;
      return a.cityBn.compareTo(b.cityBn);
    });
  }

  List<EmbassyRecord> filterByCountryBn(String? countryBn) {
    if (countryBn == null || countryBn.trim().isEmpty) return all;
    final k = countryBn.trim();
    return _all.where((e) => e.countryBn == k).toList();
  }

  List<EmbassyRecord> search(String query, {String? countryBn}) {
    final base = filterByCountryBn(countryBn);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return base;
    return base.where((e) {
      return e.nameBn.toLowerCase().contains(q) ||
          e.cityBn.toLowerCase().contains(q) ||
          e.countryBn.toLowerCase().contains(q) ||
          e.addressBn.toLowerCase().contains(q);
    }).toList();
  }
}
