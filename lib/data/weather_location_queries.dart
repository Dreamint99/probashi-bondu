import 'package:probashi_bondu/data/countries_data.dart';

/// জেলার বাংলা নাম → Open-Meteo অনুসন্ধানের জন্য ইংরেজি (নির্ভরযোগ্য মিল)।
const Map<String, String> kBdDistrictGeocodeEn = {
  'ঢাকা': 'Dhaka',
  'চট্টগ্রাম': 'Chattogram',
  'রাজশাহী': 'Rajshahi',
  'খুলনা': 'Khulna',
  'বরিশাল': 'Barisal',
  'সিলেট': 'Sylhet',
  'রংপুর': 'Rangpur',
  'ময়মনসিংহ': 'Mymensingh',
  'গাজীপুর': 'Gazipur',
  'নারায়ণগঞ্জ': 'Narayanganj',
  'কুমিল্লা': 'Comilla',
  'ফেনী': 'Feni',
  'নোয়াখালী': 'Noakhali',
  'কক্সবাজার': "Cox's Bazar",
  'বান্দরবান': 'Bandarban',
  'যশোর': 'Jessore',
  'সাতক্ষীরা': 'Satkhira',
  'বগুড়া': 'Bogra',
  'নওগাঁ': 'Naogaon',
  'রাজবাড়ী': 'Rajbari',
  'ফরিদপুর': 'Faridpur',
  'টাঙ্গাইল': 'Tangail',
  'জামালপুর': 'Jamalpur',
};

/// `kCountryOptions` এর `bn` → জিওকোডিংয়ের ইংরেজি দেশ/অঞ্চল নাম।
final Map<String, String> kCountryBnToGeocodeEn = {
  for (final e in kCountryOptions) e['bn']!: _countryEnForBn(e['bn']!),
};

String _countryEnForBn(String bn) {
  switch (bn) {
    case 'কাতার':
      return 'Qatar';
    case 'সৌদি আরব':
      return 'Saudi Arabia';
    case 'যুক্ত আরব আমিরাত':
      return 'United Arab Emirates';
    case 'কুয়েত':
      return 'Kuwait';
    case 'ওমান':
      return 'Oman';
    case 'বাহরাইন':
      return 'Bahrain';
    case 'মালয়েশিয়া':
      return 'Malaysia';
    case 'সিঙ্গাপুর':
      return 'Singapore';
    case 'জাপান':
      return 'Japan';
    case 'দক্ষিণ কোরিয়া':
      return 'South Korea';
    case 'যুক্তরাজ্য':
      return 'United Kingdom';
    case 'যুক্তরাষ্ট্র':
      return 'United States';
    case 'কানাডা':
      return 'Canada';
    case 'অস্ট্রেলিয়া':
      return 'Australia';
    case 'ইতালি':
      return 'Italy';
    case 'ফ্রান্স':
      return 'France';
    case 'জার্মানি':
      return 'Germany';
    case 'বাংলাদেশ':
      return 'Bangladesh';
    case 'ভারত':
      return 'India';
    case 'পাকিস্তান':
      return 'Pakistan';
    case 'নেপাল':
      return 'Nepal';
    default:
      return bn;
  }
}

/// জেলা বাংলা → ইংরেজি শহরের নাম (অজানা হলে বাংলাই ফেরত)।
String districtToGeocodeEn(String districtBn) {
  return kBdDistrictGeocodeEn[districtBn] ?? districtBn;
}

/// বাংলাদেশি জেলা অনুসন্ধান: প্রথমে সুনির্দিষ্ট দেশ কোড BD।
String homeDistrictSearchQuery(String districtBn) {
  final en = districtToGeocodeEn(districtBn);
  return '$en Bangladesh';
}
