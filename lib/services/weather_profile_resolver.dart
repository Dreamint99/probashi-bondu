import 'package:probashi_bondu/data/countries_data.dart';
import 'package:probashi_bondu/data/country_currency_coordinates.dart';
import 'package:probashi_bondu/data/weather_location_queries.dart';
import 'package:probashi_bondu/models/user_profile.dart';

/// প্রোফাইল থেকে আবহাওয়া টার্গেট (জিওকোড + লেবেল)।
class WeatherProfileResolver {
  WeatherProfileResolver._();

  /// বাড়ির অঞ্চল: বাংলাদেশি হলে জেলা; নয়তো জাতীয়তার দেশ।
  static WeatherLocationTarget? resolveHome(UserProfile p) {
    if (isBangladeshNationality(p.nationality)) {
      final d = p.district?.trim();
      if (d != null && d.isNotEmpty) {
        return WeatherLocationTarget(
          queryKey: 'home_bd_$d',
          displayLabelBn: d,
          geocodeQuery: homeDistrictSearchQuery(d),
          preferCountryCode: 'BD',
          fallbackLatitude: null,
          fallbackLongitude: null,
        );
      }
      return null;
    }

    final nat = p.nationality?.trim();
    if (nat == null || nat.isEmpty) return null;
    final en = kCountryBnToGeocodeEn[nat] ?? nat;
    return WeatherLocationTarget(
      queryKey: 'home_nat_$nat',
      displayLabelBn: nat,
      geocodeQuery: en,
      preferCountryCode: _countryCodeHintForNationality(nat),
      fallbackLatitude: null,
      fallbackLongitude: null,
    );
  }

  /// বর্তমান প্রবাস: `currentCountry` → জিওকোড; ব্যর্থ হলে মানচিত্রের রাজধানী স্থানাঙ্ক।
  static WeatherLocationTarget? resolveCurrent(UserProfile p) {
    final c = p.currentCountry?.trim();
    if (c == null || c.isEmpty) return null;
    final mapped = countryCurrencyCoordsForBn(c);
    final en = kCountryBnToGeocodeEn[c] ?? c;
    return WeatherLocationTarget(
      queryKey: 'current_$c',
      displayLabelBn: c,
      geocodeQuery: en,
      preferCountryCode: _countryCodeHintForBnCountry(c),
      fallbackLatitude: mapped?.latitude,
      fallbackLongitude: mapped?.longitude,
    );
  }

  static String? _countryCodeHintForNationality(String bn) {
    return _countryCodeHintForBnCountry(bn);
  }

  /// `currentCountry` / জাতীয়তার `bn` মান থেকে আনুমানিক ISO (জিওকোড ফিল্টার)।
  static String? _countryCodeHintForBnCountry(String bn) {
    switch (bn) {
      case 'বাংলাদেশ':
        return 'BD';
      case 'ভারত':
        return 'IN';
      case 'পাকিস্তান':
        return 'PK';
      case 'নেপাল':
        return 'NP';
      case 'কাতার':
        return 'QA';
      case 'সৌদি আরব':
        return 'SA';
      case 'যুক্ত আরব আমিরাত':
        return 'AE';
      case 'কুয়েত':
        return 'KW';
      case 'ওমান':
        return 'OM';
      case 'বাহরাইন':
        return 'BH';
      case 'মালয়েশিয়া':
        return 'MY';
      case 'সিঙ্গাপুর':
        return 'SG';
      case 'জাপান':
        return 'JP';
      case 'দক্ষিণ কোরিয়া':
        return 'KR';
      case 'যুক্তরাজ্য':
        return 'GB';
      case 'যুক্তরাষ্ট্র':
        return 'US';
      case 'কানাডা':
        return 'CA';
      case 'অস্ট্রেলিয়া':
        return 'AU';
      case 'ইতালি':
        return 'IT';
      case 'ফ্রান্স':
        return 'FR';
      case 'জার্মানি':
        return 'DE';
      default:
        return null;
    }
  }
}

class WeatherLocationTarget {
  const WeatherLocationTarget({
    required this.queryKey,
    required this.displayLabelBn,
    required this.geocodeQuery,
    this.preferCountryCode,
    this.fallbackLatitude,
    this.fallbackLongitude,
  });

  final String queryKey;
  final String displayLabelBn;
  final String geocodeQuery;
  final String? preferCountryCode;
  final double? fallbackLatitude;
  final double? fallbackLongitude;
}
