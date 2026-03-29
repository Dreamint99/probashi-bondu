import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:probashi_bondu/services/dashboard_market_cache.dart';

/// সোনার আনুমানিক মূল্য (টাকায়) — কী ছাড়া পাবলিক সোর্স:
/// ১) Binance `PAXGUSDT` (১ PAXG ≈ ১ ট্রয় আউন্স স্বর্ণের মার্কেট মূল্য, USD)
/// ২) Frankfurter `USD→BDT`
///
/// এটি বিনিয়োগ পরামর্শ নয় — শুধু দ্রুত রেফারেন্স।
class GoldPriceService {
  GoldPriceService._();

  static const _ttl = Duration(hours: 3);
  static const _troyOzGrams = 31.1034768;
  static final _client = http.Client();

  static Future<GoldPriceSnapshot?> fetchBdtEstimate() async {
    final now = DateTime.now();
    final cached = await DashboardMarketCache.loadGold();
    if (cached != null &&
        cached.bdtPerTroyOz > 0 &&
        now.millisecondsSinceEpoch - cached.fetchedAtMs < _ttl.inMilliseconds) {
      return GoldPriceSnapshot(
        bdtPerTroyOz: cached.bdtPerTroyOz,
        bdtPerGram: cached.bdtPerGram,
        fetchedAt: DateTime.fromMillisecondsSinceEpoch(cached.fetchedAtMs),
        isStale: false,
        sourceNoteBn: cached.sourceNoteBn,
      );
    }

    try {
      final paxgUsd = await _binancePaxgUsdt();
      final usdBdt = await _frankfurterUsdBdt();
      final bdtOz = paxgUsd * usdBdt;
      final bdtGram = bdtOz / _troyOzGrams;
      final note = 'আনুমানিক (PAXG/USD × USD→BDT) · বাজার পরিবর্তনশীল';
      final snap = GoldPriceSnapshot(
        bdtPerTroyOz: bdtOz,
        bdtPerGram: bdtGram,
        fetchedAt: DateTime.now(),
        isStale: false,
        sourceNoteBn: note,
      );
      await DashboardMarketCache.saveGold(
        GoldCachePayload(
          bdtPerTroyOz: snap.bdtPerTroyOz,
          bdtPerGram: snap.bdtPerGram,
          fetchedAtMs: snap.fetchedAt.millisecondsSinceEpoch,
          sourceNoteBn: snap.sourceNoteBn,
        ),
      );
      return snap;
    } catch (_) {
      if (cached != null && cached.bdtPerTroyOz > 0) {
        return GoldPriceSnapshot(
          bdtPerTroyOz: cached.bdtPerTroyOz,
          bdtPerGram: cached.bdtPerGram,
          fetchedAt: DateTime.fromMillisecondsSinceEpoch(cached.fetchedAtMs),
          isStale: true,
          sourceNoteBn: cached.sourceNoteBn,
        );
      }
      return null;
    }
  }

  static Future<double> _binancePaxgUsdt() async {
    final uri = Uri.parse('https://api.binance.com/api/v3/ticker/price?symbol=PAXGUSDT');
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw Exception('binance ${res.statusCode}');
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final p = j['price'] as String?;
    if (p == null) throw Exception('no price');
    return double.parse(p);
  }

  static Future<double> _frankfurterUsdBdt() async {
    final uri = Uri.parse('https://api.frankfurter.app/latest?from=USD&to=BDT');
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw Exception('fx ${res.statusCode}');
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final rates = j['rates'] as Map<String, dynamic>?;
    final v = rates?['BDT'];
    if (v == null) throw Exception('no bdt');
    return (v as num).toDouble();
  }
}

class GoldPriceSnapshot {
  GoldPriceSnapshot({
    required this.bdtPerTroyOz,
    required this.bdtPerGram,
    required this.fetchedAt,
    required this.isStale,
    required this.sourceNoteBn,
  });

  final double bdtPerTroyOz;
  final double bdtPerGram;
  final DateTime fetchedAt;
  final bool isStale;
  final String sourceNoteBn;
}
