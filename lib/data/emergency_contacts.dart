/// জরুরি যোগাযোগ — প্রদর্শন বাংলায়; `telUri` কলের জন্য (আন্তর্জাতিক ফরম্যাট পছন্দনীয়)।
class EmergencyContact {
  const EmergencyContact({
    required this.categoryBn,
    required this.titleBn,
    required this.subtitleBn,
    required this.telUri,
  });

  final String categoryBn;
  final String titleBn;
  final String subtitleBn;
  /// `tel:` স্কিমের জন্য, যেমন +8801712345678 বা 999
  final String telUri;
}

/// বিভাগ অনুযায়ী গ্রুপ (একই categoryBn একাধিক সারিতে পুনরাবৃত্তি হতে পারে)।
final List<EmergencyContact> kEmergencyContactsOrdered = [
  const EmergencyContact(
    categoryBn: 'বাংলাদেশ',
    titleBn: 'জাতীয় জরুরি সেবা',
    subtitleBn: 'পুলিশ · অ্যাম্বুলেন্স · ফায়ার — ৯৯৯',
    telUri: '999',
  ),
  const EmergencyContact(
    categoryBn: 'বাংলাদেশ',
    titleBn: 'মহিলা ও শিশু সহায়তা',
    subtitleBn: 'জাতীয় হেল্পলাইন — ১০৯',
    telUri: '109',
  ),
  const EmergencyContact(
    categoryBn: 'বাংলাদেশ',
    titleBn: 'শিশু সুরক্ষা',
    subtitleBn: 'চাইল্ড হেল্পলাইন — ১০৯৮',
    telUri: '1098',
  ),
  const EmergencyContact(
    categoryBn: 'বাংলাদেশ',
    titleBn: 'শ্রমিক তথ্য ও অভিযোগ',
    subtitleBn: 'মন্ত্রণালয়ের তথ্য লাইন — ১৬৩',
    telUri: '163',
  ),
  const EmergencyContact(
    categoryBn: 'সংযুক্ত আরব আমিরাত',
    titleBn: 'জরুরি (পুলিশ / অ্যাম্বুলেন্স / ফায়ার)',
    subtitleBn: '৯৯৯',
    telUri: '999',
  ),
  const EmergencyContact(
    categoryBn: 'সৌদি আরব',
    titleBn: 'পুলিশ',
    subtitleBn: '৯৯৯',
    telUri: '999',
  ),
  const EmergencyContact(
    categoryBn: 'সৌদি আরব',
    titleBn: 'জরুরি চিকিৎসা ও ফায়ার',
    subtitleBn: '৯৯৭',
    telUri: '997',
  ),
  const EmergencyContact(
    categoryBn: 'কাতার',
    titleBn: 'জরুরি',
    subtitleBn: '৯৯৯',
    telUri: '999',
  ),
  const EmergencyContact(
    categoryBn: 'ইউরোপ ও অন্যান্য',
    titleBn: 'ইউরোপীয় জরুরি নম্বর',
    subtitleBn: '১১২ (অনেক দেশে)',
    telUri: '112',
  ),
  const EmergencyContact(
    categoryBn: 'যুক্তরাষ্ট্র / কানাডা',
    titleBn: 'জরুরি',
    subtitleBn: '৯১১',
    telUri: '911',
  ),
  const EmergencyContact(
    categoryBn: 'দূতাবাস ও কনস্যুলার',
    titleBn: 'বাংলাদেশ মিশনের জরুরি লাইন',
    subtitleBn: 'আপনার দেশের দূতাবাস তালিকায় ফোন নম্বর দেখুন — টুলস → দূতাবাস',
    telUri: '',
  ),
];
