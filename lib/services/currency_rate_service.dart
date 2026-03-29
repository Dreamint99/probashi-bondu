import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:probashi_bondu/data/country_currency_coordinates.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/services/dashboard_market_cache.dart';

/// বিনামূল্যে হার: [Frankfurter](https://www.frankfurter.app/) (ECB) + ফলব্যাক exchangerate.host
class CurrencyRateService {
  CurrencyRateService._();

  static const _ttl = Duration(hours: 8);
  static final _client = http.Client();

  /// `isStale` = নেটওয়ার্ক ব্যর্থ হলে ক্যাশ থেকে লোড।
  static Future<CurrencyRateSnapshot?> fetchForProfile(UserProfile? profile) async {
    final display = currencyDisplayForProfile(profile?.currentCountry);
    final now = DateTime.now();

    final cached = await DashboardMarketCache.loadCurrency();
    if (cached != null &&
        cached.fromCode == display.currencyCode &&
        now.millisecondsSinceEpoch - cached.fetchedAtMs < _ttl.inMilliseconds) {
      return CurrencyRateSnapshot(
        fromCode: cached.fromCode,
        bdtPerUnit: cached.bdtPerUnit,
        labelBn: cached.labelBn,
        fetchedAt: DateTime.fromMillisecondsSinceEpoch(cached.fetchedAtMs),
        isStale: false,
      );
    }

    double? rate;
    try {
      rate = await _frankfurter(display.currencyCode);
    } catch (_) {
      try {
        rate = await _exchangerateHost(display.currencyCode);
      } catch (_) {
        rate = null;
      }
    }

    if (rate != null && rate > 0) {
      final snap = CurrencyRateSnapshot(
        fromCode: display.currencyCode,
        bdtPerUnit: rate,
        labelBn: display.labelBn,
        fetchedAt: DateTime.now(),
        isStale: false,
      );
      await DashboardMarketCache.saveCurrency(
        CurrencyCachePayload(
          fromCode: snap.fromCode,
          bdtPerUnit: snap.bdtPerUnit,
          fetchedAtMs: snap.fetchedAt.millisecondsSinceEpoch,
          labelBn: snap.labelBn,
        ),
      );
      return snap;
    }

    if (cached != null && cached.fromCode == display.currencyCode && cached.bdtPerUnit > 0) {
      return CurrencyRateSnapshot(
        fromCode: cached.fromCode,
        bdtPerUnit: cached.bdtPerUnit,
        labelBn: cached.labelBn,
        fetchedAt: DateTime.fromMillisecondsSinceEpoch(cached.fetchedAtMs),
        isStale: true,
      );
    }

    return null;
  }

  static Future<double> _frankfurter(String from) async {
    final uri = Uri.parse('https://api.frankfurter.app/latest?from=$from&to=BDT');
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw Exception('frankfurter ${res.statusCode}');
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final rates = j['rates'] as Map<String, dynamic>?;
    final v = rates?['BDT'];
    if (v == null) throw Exception('no BDT');
    return (v as num).toDouble();
  }

  static Future<double> _exchangerateHost(String from) async {
    final uri = Uri.parse('https://api.exchangerate.host/convert?from=$from&to=BDT&amount=1');
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw Exception('er.host ${res.statusCode}');
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    if (j['success'] != true) throw Exception('er.host fail');
    final r = j['result'];
    if (r == null) throw Exception('no result');
    return (r as num).toDouble();
  }
}

class CurrencyRateSnapshot {
  CurrencyRateSnapshot({
    required this.fromCode,
    required this.bdtPerUnit,
    required this.labelBn,
    required this.fetchedAt,
    required this.isStale,
  });

  final String fromCode;
  final double bdtPerUnit;
  final String labelBn;
  final DateTime fetchedAt;
  final bool isStale;
}
