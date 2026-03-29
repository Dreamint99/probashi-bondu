import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// ড্যাশবোর্ড আবহাওয়া ক্যাশ (শেষ সফল ফেচ)।
class DashboardWeatherCache {
  DashboardWeatherCache._();

  static const _homeKey = 'pb_dash_weather_home_v1';
  static const _currentKey = 'pb_dash_weather_current_v1';

  static Future<void> saveHome(WeatherCachePayload p) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_homeKey, jsonEncode(p.toJson()));
  }

  static Future<WeatherCachePayload?> loadHome() async {
    return _load(_homeKey);
  }

  static Future<void> saveCurrent(WeatherCachePayload p) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_currentKey, jsonEncode(p.toJson()));
  }

  static Future<WeatherCachePayload?> loadCurrent() async {
    return _load(_currentKey);
  }

  static Future<WeatherCachePayload?> _load(String key) async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(key);
    if (s == null || s.isEmpty) return null;
    try {
      return WeatherCachePayload.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

class WeatherCachePayload {
  WeatherCachePayload({
    required this.queryKey,
    required this.locationLabelBn,
    required this.latitude,
    required this.longitude,
    required this.temperatureC,
    required this.tempMinC,
    required this.tempMaxC,
    required this.weatherCode,
    required this.conditionLabelBn,
    required this.precipitationChanceMax,
    required this.windKmh,
    required this.fetchedAtMs,
  });

  final String queryKey;
  final String locationLabelBn;
  final double latitude;
  final double longitude;
  final double temperatureC;
  final double tempMinC;
  final double tempMaxC;
  final int weatherCode;
  final String conditionLabelBn;
  final int? precipitationChanceMax;
  final double? windKmh;
  final int fetchedAtMs;

  Map<String, dynamic> toJson() => {
        'queryKey': queryKey,
        'locationLabelBn': locationLabelBn,
        'latitude': latitude,
        'longitude': longitude,
        'temperatureC': temperatureC,
        'tempMinC': tempMinC,
        'tempMaxC': tempMaxC,
        'weatherCode': weatherCode,
        'conditionLabelBn': conditionLabelBn,
        'precipitationChanceMax': precipitationChanceMax,
        'windKmh': windKmh,
        'fetchedAtMs': fetchedAtMs,
      };

  static WeatherCachePayload fromJson(Map<String, dynamic> j) {
    return WeatherCachePayload(
      queryKey: j['queryKey'] as String? ?? '',
      locationLabelBn: j['locationLabelBn'] as String? ?? '',
      latitude: (j['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (j['longitude'] as num?)?.toDouble() ?? 0,
      temperatureC: (j['temperatureC'] as num?)?.toDouble() ?? 0,
      tempMinC: (j['tempMinC'] as num?)?.toDouble() ?? 0,
      tempMaxC: (j['tempMaxC'] as num?)?.toDouble() ?? 0,
      weatherCode: (j['weatherCode'] as num?)?.toInt() ?? 0,
      conditionLabelBn: j['conditionLabelBn'] as String? ?? '',
      precipitationChanceMax: (j['precipitationChanceMax'] as num?)?.toInt(),
      windKmh: (j['windKmh'] as num?)?.toDouble(),
      fetchedAtMs: (j['fetchedAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}
