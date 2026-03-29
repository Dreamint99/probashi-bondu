import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/models/weather_snapshot.dart';
import 'package:probashi_bondu/services/dashboard_weather_cache.dart';
import 'package:probashi_bondu/services/open_meteo_forecast_service.dart';
import 'package:probashi_bondu/services/open_meteo_geocoding_service.dart';
import 'package:probashi_bondu/services/weather_profile_resolver.dart';
import 'package:probashi_bondu/utils/weather_code_bn.dart';

/// ড্যাশবোর্ড আবহাওয়া: জিওকোড + ফোরকাস্ট + ক্যাশ।
class WeatherDashboardService {
  WeatherDashboardService._();

  static const _ttl = Duration(minutes: 45);

  static Future<WeatherSlotOutcome> fetchHome(UserProfile profile) async {
    final target = WeatherProfileResolver.resolveHome(profile);
    if (target == null) {
      return const WeatherSlotOutcome(
        snapshot: null,
        emptyMessageBn:
            'নিজের জেলার আবহাওয়া দেখতে প্রোফাইলে জাতীয়তা ও জেলা সেট করুন। বাংলাদেশি হলে অবশ্যই জেলা বেছে নিন।',
      );
    }
    return _fetchForTarget(
      target: target,
      load: DashboardWeatherCache.loadHome,
      save: DashboardWeatherCache.saveHome,
    );
  }

  static Future<WeatherSlotOutcome> fetchCurrent(UserProfile profile) async {
    final target = WeatherProfileResolver.resolveCurrent(profile);
    if (target == null) {
      return const WeatherSlotOutcome(
        snapshot: null,
        emptyMessageBn: 'বর্তমান দেশের তথ্য পাওয়া যায়নি। প্রোফাইল আপডেট করুন।',
      );
    }
    return _fetchForTarget(
      target: target,
      load: DashboardWeatherCache.loadCurrent,
      save: DashboardWeatherCache.saveCurrent,
    );
  }

  static Future<WeatherSlotOutcome> _fetchForTarget({
    required WeatherLocationTarget target,
    required Future<WeatherCachePayload?> Function() load,
    required Future<void> Function(WeatherCachePayload) save,
  }) async {
    final now = DateTime.now();
    final cached = await load();
    if (cached != null &&
        cached.queryKey == target.queryKey &&
        now.millisecondsSinceEpoch - cached.fetchedAtMs < _ttl.inMilliseconds) {
      return WeatherSlotOutcome(
        snapshot: _fromPayload(cached, isStale: false),
        emptyMessageBn: null,
      );
    }

    double? lat;
    double? lon;

    try {
      final geo = await OpenMeteoGeocodingService.search(
        target.geocodeQuery,
        preferCountryCode: target.preferCountryCode,
      );
      if (geo != null) {
        lat = geo.latitude;
        lon = geo.longitude;
      } else if (target.fallbackLatitude != null && target.fallbackLongitude != null) {
        lat = target.fallbackLatitude;
        lon = target.fallbackLongitude;
      }

      if (lat == null || lon == null) {
        return _fallbackToCache(cached, target);
      }

      final snap = await OpenMeteoForecastService.fetchToday(
        latitude: lat,
        longitude: lon,
        locationLabelBn: target.displayLabelBn,
      );

      if (snap != null) {
        await save(
          WeatherCachePayload(
            queryKey: target.queryKey,
            locationLabelBn: target.displayLabelBn,
            latitude: lat,
            longitude: lon,
            temperatureC: snap.temperatureC,
            tempMinC: snap.tempMinC,
            tempMaxC: snap.tempMaxC,
            weatherCode: snap.weatherCode,
            conditionLabelBn: snap.conditionLabelBn,
            precipitationChanceMax: snap.precipitationChanceMax,
            windKmh: snap.windKmh,
            fetchedAtMs: snap.fetchedAt.millisecondsSinceEpoch,
          ),
        );
        return WeatherSlotOutcome(snapshot: snap, emptyMessageBn: null);
      }
    } catch (_) {
      return _fallbackToCache(cached, target);
    }

    return _fallbackToCache(cached, target);
  }

  static WeatherSlotOutcome _fallbackToCache(WeatherCachePayload? cached, WeatherLocationTarget target) {
    if (cached != null && cached.queryKey == target.queryKey) {
      return WeatherSlotOutcome(
        snapshot: _fromPayload(cached, isStale: true),
        emptyMessageBn: null,
      );
    }
    return const WeatherSlotOutcome(
      snapshot: null,
      emptyMessageBn: 'আবহাওয়া লোড করা যায়নি। আবার চেষ্টা করুন।',
    );
  }

  static WeatherSnapshot _fromPayload(WeatherCachePayload p, {required bool isStale}) {
    return WeatherSnapshot(
      locationLabelBn: p.locationLabelBn,
      temperatureC: p.temperatureC,
      tempMinC: p.tempMinC,
      tempMaxC: p.tempMaxC,
      weatherCode: p.weatherCode,
      conditionLabelBn: p.conditionLabelBn.isNotEmpty ? p.conditionLabelBn : weatherConditionBn(p.weatherCode),
      precipitationChanceMax: p.precipitationChanceMax,
      windKmh: p.windKmh,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(p.fetchedAtMs),
      isStale: isStale,
    );
  }
}

class WeatherSlotOutcome {
  const WeatherSlotOutcome({
    required this.snapshot,
    required this.emptyMessageBn,
  });

  final WeatherSnapshot? snapshot;
  final String? emptyMessageBn;
}
