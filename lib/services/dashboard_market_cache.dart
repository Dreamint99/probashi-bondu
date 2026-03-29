import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// ড্যাশবোর্ড মুদ্রা/সোনার শেষ সফল রেসপন্স।
class DashboardMarketCache {
  DashboardMarketCache._();

  static const _currencyKey = 'pb_dash_currency_cache_v1';
  static const _goldKey = 'pb_dash_gold_cache_v1';

  static Future<void> saveCurrency(CurrencyCachePayload p) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_currencyKey, jsonEncode(p.toJson()));
  }

  static Future<CurrencyCachePayload?> loadCurrency() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(_currencyKey);
    if (s == null || s.isEmpty) return null;
    try {
      return CurrencyCachePayload.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveGold(GoldCachePayload p) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_goldKey, jsonEncode(p.toJson()));
  }

  static Future<GoldCachePayload?> loadGold() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(_goldKey);
    if (s == null || s.isEmpty) return null;
    try {
      return GoldCachePayload.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

class CurrencyCachePayload {
  CurrencyCachePayload({
    required this.fromCode,
    required this.bdtPerUnit,
    required this.fetchedAtMs,
    required this.labelBn,
  });

  final String fromCode;
  final double bdtPerUnit;
  final int fetchedAtMs;
  final String labelBn;

  Map<String, dynamic> toJson() => {
        'fromCode': fromCode,
        'bdtPerUnit': bdtPerUnit,
        'fetchedAtMs': fetchedAtMs,
        'labelBn': labelBn,
      };

  static CurrencyCachePayload fromJson(Map<String, dynamic> j) {
    return CurrencyCachePayload(
      fromCode: j['fromCode'] as String? ?? 'USD',
      bdtPerUnit: (j['bdtPerUnit'] as num?)?.toDouble() ?? 0,
      fetchedAtMs: (j['fetchedAtMs'] as num?)?.toInt() ?? 0,
      labelBn: j['labelBn'] as String? ?? '',
    );
  }
}

class GoldCachePayload {
  GoldCachePayload({
    required this.bdtPerTroyOz,
    required this.bdtPerGram,
    required this.fetchedAtMs,
    required this.sourceNoteBn,
  });

  final double bdtPerTroyOz;
  final double bdtPerGram;
  final int fetchedAtMs;
  final String sourceNoteBn;

  Map<String, dynamic> toJson() => {
        'bdtPerTroyOz': bdtPerTroyOz,
        'bdtPerGram': bdtPerGram,
        'fetchedAtMs': fetchedAtMs,
        'sourceNoteBn': sourceNoteBn,
      };

  static GoldCachePayload fromJson(Map<String, dynamic> j) {
    return GoldCachePayload(
      bdtPerTroyOz: (j['bdtPerTroyOz'] as num?)?.toDouble() ?? 0,
      bdtPerGram: (j['bdtPerGram'] as num?)?.toDouble() ?? 0,
      fetchedAtMs: (j['fetchedAtMs'] as num?)?.toInt() ?? 0,
      sourceNoteBn: j['sourceNoteBn'] as String? ?? '',
    );
  }
}
