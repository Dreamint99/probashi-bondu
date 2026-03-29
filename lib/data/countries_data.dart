/// অনুসন্ধানযোগ্য দেশ তালিকা (বাংলা নাম প্রাধান্য)
const List<Map<String, String>> kCountryOptions = [
  {'bn': 'কাতার', 'q': 'qatar কাতার'},
  {'bn': 'সৌদি আরব', 'q': 'saudi সৌদি'},
  {'bn': 'যুক্ত আরব আমিরাত', 'q': 'uae emirates আমিরাত'},
  {'bn': 'কুয়েত', 'q': 'kuwait'},
  {'bn': 'ওমান', 'q': 'oman'},
  {'bn': 'বাহরাইন', 'q': 'bahrain'},
  {'bn': 'মালয়েশিয়া', 'q': 'malaysia'},
  {'bn': 'সিঙ্গাপুর', 'q': 'singapore'},
  {'bn': 'জাপান', 'q': 'japan'},
  {'bn': 'দক্ষিণ কোরিয়া', 'q': 'korea'},
  {'bn': 'যুক্তরাজ্য', 'q': 'uk britain england'},
  {'bn': 'যুক্তরাষ্ট্র', 'q': 'usa america'},
  {'bn': 'কানাডা', 'q': 'canada'},
  {'bn': 'অস্ট্রেলিয়া', 'q': 'australia'},
  {'bn': 'ইতালি', 'q': 'italy'},
  {'bn': 'ফ্রান্স', 'q': 'france'},
  {'bn': 'জার্মানি', 'q': 'germany'},
  {'bn': 'বাংলাদেশ', 'q': 'bangladesh বাংলাদেশ'},
  {'bn': 'ভারত', 'q': 'india ভারত'},
  {'bn': 'পাকিস্তান', 'q': 'pakistan'},
  {'bn': 'নেপাল', 'q': 'nepal'},
];

bool isBangladeshNationality(String? nationality) {
  if (nationality == null || nationality.isEmpty) return false;
  final n = nationality.toLowerCase();
  return n.contains('bangladesh') || n.contains('বাংলাদেশ');
}
