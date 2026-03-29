import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// স্মার্ট নোটিফিকেশন পছন্দ (লোকাল সূচি + ইনবক্স)।
class NotificationPrefsStore extends ChangeNotifier {
  NotificationPrefsStore() {
    _load();
  }

  static const _kMaster = 'pb_notif_master_v2';
  static const _kDoc = 'pb_notif_doc_v2';
  static const _kDaily = 'pb_notif_daily_v2';
  static const _kTips = 'pb_notif_tips_v2';
  static const _kActivity = 'pb_notif_activity_v2';
  static const _kRemit = 'pb_pref_notif_remit_v1';
  static const _kPrayer = 'pb_pref_notif_prayer_v1';

  bool _master = true;
  bool _doc = true;
  bool _daily = true;
  bool _tips = true;
  bool _activity = true;
  bool _remit = true;
  bool _prayer = true;
  bool _ready = false;

  bool get isReady => _ready;
  bool get masterEnabled => _master;
  bool get documentAlerts => _doc;
  bool get dailyLifeAndMotivation => _daily;
  bool get featureTips => _tips;
  bool get activityNudges => _activity;
  bool get remittanceAlerts => _remit;
  bool get prayerAlerts => _prayer;

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    _master = p.getBool(_kMaster) ?? true;
    _doc = p.getBool(_kDoc) ?? true;
    _daily = p.getBool(_kDaily) ?? true;
    _tips = p.getBool(_kTips) ?? true;
    _activity = p.getBool(_kActivity) ?? true;
    _remit = p.getBool(_kRemit) ?? true;
    _prayer = p.getBool(_kPrayer) ?? true;
    _ready = true;
    notifyListeners();
  }

  Future<void> setMasterEnabled(bool v) async {
    _master = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kMaster, v);
  }

  Future<void> setDocumentAlerts(bool v) async {
    _doc = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kDoc, v);
  }

  Future<void> setDailyLifeAndMotivation(bool v) async {
    _daily = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kDaily, v);
  }

  Future<void> setFeatureTips(bool v) async {
    _tips = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kTips, v);
  }

  Future<void> setActivityNudges(bool v) async {
    _activity = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kActivity, v);
  }

  Future<void> setRemittanceAlerts(bool v) async {
    _remit = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kRemit, v);
  }

  Future<void> setPrayerAlerts(bool v) async {
    _prayer = v;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kPrayer, v);
  }
}
