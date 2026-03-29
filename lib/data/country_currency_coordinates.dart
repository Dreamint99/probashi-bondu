/// প্রোফাইলের `currentCountry` (বাংলা নাম) → ISO মুদ্রা কোড + রাজধানীর স্থানাঙ্ক (নামাজ/রেট)।
class CountryCurrencyCoords {
  const CountryCurrencyCoords({
    required this.currencyCode,
    required this.latitude,
    required this.longitude,
    required this.labelBn,
  });

  final String currencyCode;
  final double latitude;
  final double longitude;
  final String labelBn;
}

/// `kCountryOptions` এর `bn` মানের সাথে মিল রেখে।
CountryCurrencyCoords? countryCurrencyCoordsForBn(String? countryBn) {
  if (countryBn == null || countryBn.trim().isEmpty) return null;
  final k = countryBn.trim();
  return _byCountryBn[k];
}

const _defaultBangladesh = CountryCurrencyCoords(
  currencyCode: 'BDT',
  latitude: 23.810331,
  longitude: 90.412521,
  labelBn: 'ঢাকা (ডিফল্ট)',
);

/// বাংলাদেশে থাকলে USD রেফারেন্স দেখানোর জন্য।
const CountryCurrencyCoords usdReference = CountryCurrencyCoords(
  currencyCode: 'USD',
  latitude: 40.7128,
  longitude: -74.0060,
  labelBn: 'USD (রেফারেন্স)',
);

CountryCurrencyCoords resolveCoordsForProfile(String? currentCountryBn) {
  return countryCurrencyCoordsForBn(currentCountryBn) ?? _defaultBangladesh;
}

/// মুদ্রা কার্ড: স্থানীয় কোড (BDT হলে USD রেফারেন্স)।
CountryCurrencyCoords currencyDisplayForProfile(String? currentCountryBn) {
  final r = countryCurrencyCoordsForBn(currentCountryBn);
  if (r == null || r.currencyCode == 'BDT') {
    return usdReference;
  }
  return r;
}

final Map<String, CountryCurrencyCoords> _byCountryBn = {
  'কাতার': CountryCurrencyCoords(currencyCode: 'QAR', latitude: 25.2854, longitude: 51.5310, labelBn: 'দোহা, কাতার'),
  'সৌদি আরব': CountryCurrencyCoords(currencyCode: 'SAR', latitude: 24.7136, longitude: 46.6753, labelBn: 'রিয়াদ, সৌদি'),
  'যুক্ত আরব আমিরাত': CountryCurrencyCoords(currencyCode: 'AED', latitude: 25.2048, longitude: 55.2708, labelBn: 'দুবাই, আমিরাত'),
  'কুয়েত': CountryCurrencyCoords(currencyCode: 'KWD', latitude: 29.3759, longitude: 47.9774, labelBn: 'কুয়েত সিটি'),
  'ওমান': CountryCurrencyCoords(currencyCode: 'OMR', latitude: 23.5880, longitude: 58.3829, labelBn: 'মাসকাট'),
  'বাহরাইন': CountryCurrencyCoords(currencyCode: 'BHD', latitude: 26.0667, longitude: 50.5577, labelBn: 'মানামা'),
  'মালয়েশিয়া': CountryCurrencyCoords(currencyCode: 'MYR', latitude: 3.1390, longitude: 101.6869, labelBn: 'কুয়ালালামপুর'),
  'সিঙ্গাপুর': CountryCurrencyCoords(currencyCode: 'SGD', latitude: 1.3521, longitude: 103.8198, labelBn: 'সিঙ্গাপুর'),
  'জাপান': CountryCurrencyCoords(currencyCode: 'JPY', latitude: 35.6762, longitude: 139.6503, labelBn: 'টোকিও'),
  'দক্ষিণ কোরিয়া': CountryCurrencyCoords(currencyCode: 'KRW', latitude: 37.5665, longitude: 126.9780, labelBn: 'সিউল'),
  'যুক্তরাজ্য': CountryCurrencyCoords(currencyCode: 'GBP', latitude: 51.5074, longitude: -0.1278, labelBn: 'লন্ডন'),
  'যুক্তরাষ্ট্র': CountryCurrencyCoords(currencyCode: 'USD', latitude: 38.9072, longitude: -77.0369, labelBn: 'ওয়াশিংটন ডি.সি.'),
  'কানাডা': CountryCurrencyCoords(currencyCode: 'CAD', latitude: 45.4215, longitude: -75.6972, labelBn: 'অটোয়া'),
  'অস্ট্রেলিয়া': CountryCurrencyCoords(currencyCode: 'AUD', latitude: -35.2809, longitude: 149.1300, labelBn: 'ক্যানবেরা'),
  'ইতালি': CountryCurrencyCoords(currencyCode: 'EUR', latitude: 41.9028, longitude: 12.4964, labelBn: 'রোম'),
  'ফ্রান্স': CountryCurrencyCoords(currencyCode: 'EUR', latitude: 48.8566, longitude: 2.3522, labelBn: 'প্যারিস'),
  'জার্মানি': CountryCurrencyCoords(currencyCode: 'EUR', latitude: 52.5200, longitude: 13.4050, labelBn: 'বার্লিন'),
  'বাংলাদেশ': _defaultBangladesh,
  'ভারত': CountryCurrencyCoords(currencyCode: 'INR', latitude: 28.6139, longitude: 77.2090, labelBn: 'নয়াদিল্লি'),
  'পাকিস্তান': CountryCurrencyCoords(currencyCode: 'PKR', latitude: 33.6844, longitude: 73.0479, labelBn: 'ইসলামাবাদ'),
  'নেপাল': CountryCurrencyCoords(currencyCode: 'NPR', latitude: 27.7172, longitude: 85.3240, labelBn: 'কাঠমান্ডু'),
};
