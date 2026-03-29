import 'dart:convert';

import 'package:http/http.dart' as http;

/// Open-Meteo Geocoding API (বিনামূল্যে, কী লাগে না)।
/// https://open-meteo.com/en/docs/geocoding-api
class OpenMeteoGeocodingService {
  OpenMeteoGeocodingService._();

  static final _client = http.Client();

  static Future<GeocodeResult?> search(
    String query, {
    String? preferCountryCode,
    int count = 8,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return null;
    final uri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': q,
        'count': '$count',
        'language': 'en',
        'format': 'json',
      },
    );
    final res = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) return null;
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final list = j['results'] as List<dynamic>?;
    if (list == null || list.isEmpty) return null;

    GeocodeResult? parse(Map<String, dynamic> m) {
      final lat = (m['latitude'] as num?)?.toDouble();
      final lon = (m['longitude'] as num?)?.toDouble();
      if (lat == null || lon == null) return null;
      final name = m['name'] as String? ?? '';
      final cc = (m['country_code'] as String?)?.toUpperCase();
      return GeocodeResult(latitude: lat, longitude: lon, name: name, countryCode: cc);
    }

    final hits = <GeocodeResult>[];
    for (final e in list) {
      final r = parse(e as Map<String, dynamic>);
      if (r != null) hits.add(r);
    }
    if (hits.isEmpty) return null;

    if (preferCountryCode != null && preferCountryCode.isNotEmpty) {
      final want = preferCountryCode.toUpperCase();
      for (final h in hits) {
        if (h.countryCode == want) return h;
      }
    }
    return hits.first;
  }
}

class GeocodeResult {
  const GeocodeResult({
    required this.latitude,
    required this.longitude,
    required this.name,
    this.countryCode,
  });

  final double latitude;
  final double longitude;
  final String name;
  final String? countryCode;
}
