/// ড্যাশবোর্ডে দেখানোর জন্য আবহাওয়ার স্ন্যাপশট।
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.locationLabelBn,
    required this.temperatureC,
    required this.tempMinC,
    required this.tempMaxC,
    required this.weatherCode,
    required this.conditionLabelBn,
    required this.precipitationChanceMax,
    required this.windKmh,
    required this.fetchedAt,
    required this.isStale,
  });

  final String locationLabelBn;
  final double temperatureC;
  final double tempMinC;
  final double tempMaxC;
  final int weatherCode;
  final String conditionLabelBn;

  /// আজ (দৈনিক) সর্বোচ্চ বৃষ্টির সম্ভাবনা %, না থাকলে null।
  final int? precipitationChanceMax;
  final double? windKmh;
  final DateTime fetchedAt;
  final bool isStale;
}
