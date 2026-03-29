import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:probashi_bondu/models/weather_snapshot.dart';
import 'package:probashi_bondu/utils/weather_code_bn.dart';

/// Open-Meteo Forecast API (বিনামূল্যে)।
/// https://open-meteo.com/en/docs
class OpenMeteoForecastService {
  OpenMeteoForecastService._();

  static final _client = http.Client();

  static Future<WeatherSnapshot?> fetchToday({
    required double latitude,
    required double longitude,
    required String locationLabelBn,
    DateTime? fetchedAt,
    bool isStale = false,
  }) async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': 'temperature_2m,weather_code,wind_speed_10m',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'auto',
        'forecast_days': '1',
      },
    );
    final res = await _client.get(uri).timeout(const Duration(seconds: 14));
    if (res.statusCode != 200) return null;
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    final cur = j['current'] as Map<String, dynamic>?;
    final daily = j['daily'] as Map<String, dynamic>?;
    if (cur == null || daily == null) return null;

    final temp = (cur['temperature_2m'] as num?)?.toDouble();
    final code = (cur['weather_code'] as num?)?.toInt() ?? 0;
    final wind = (cur['wind_speed_10m'] as num?)?.toDouble();

    final tMax = _dailyFirstDouble(daily['temperature_2m_max']);
    final tMin = _dailyFirstDouble(daily['temperature_2m_min']);
    final pMax = _dailyFirstInt(daily['precipitation_probability_max']);

    if (temp == null || tMax == null || tMin == null) return null;

    final now = fetchedAt ?? DateTime.now();
    return WeatherSnapshot(
      locationLabelBn: locationLabelBn,
      temperatureC: temp,
      tempMinC: tMin,
      tempMaxC: tMax,
      weatherCode: code,
      conditionLabelBn: weatherConditionBn(code),
      precipitationChanceMax: pMax,
      windKmh: wind,
      fetchedAt: now,
      isStale: isStale,
    );
  }

  static double? _dailyFirstDouble(dynamic list) {
    if (list is! List || list.isEmpty) return null;
    return (list.first as num?)?.toDouble();
  }

  static int? _dailyFirstInt(dynamic list) {
    if (list is! List || list.isEmpty) return null;
    final v = list.first;
    if (v == null) return null;
    return (v as num).toInt();
  }
}
