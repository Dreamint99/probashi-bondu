/// বাংলাদেশের বিদেশে অবস্থিত দূতাবাস/হাইকমিশন রেকর্ড।
class EmbassyRecord {
  const EmbassyRecord({
    required this.id,
    required this.countryBn,
    required this.cityBn,
    required this.nameBn,
    required this.addressBn,
    this.phone,
    this.email,
    this.mapUrl,
    this.hoursBn,
    this.emergencyBn,
  });

  final String id;
  final String countryBn;
  final String cityBn;
  final String nameBn;
  final String addressBn;
  final String? phone;
  final String? email;
  final String? mapUrl;
  final String? hoursBn;

  /// জরুরি যোগাযোগ / হটলাইন (বাংলা টেক্সট বা নম্বর)।
  final String? emergencyBn;

  factory EmbassyRecord.fromJson(Map<String, dynamic> j) {
    return EmbassyRecord(
      id: j['id'] as String? ?? '',
      countryBn: j['countryBn'] as String? ?? '',
      cityBn: j['cityBn'] as String? ?? '',
      nameBn: j['nameBn'] as String? ?? '',
      addressBn: j['addressBn'] as String? ?? '',
      phone: j['phone'] as String?,
      email: j['email'] as String?,
      mapUrl: j['mapUrl'] as String?,
      hoursBn: j['hoursBn'] as String?,
      emergencyBn: j['emergencyBn'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryBn': countryBn,
        'cityBn': cityBn,
        'nameBn': nameBn,
        'addressBn': addressBn,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (mapUrl != null) 'mapUrl': mapUrl,
        if (hoursBn != null) 'hoursBn': hoursBn,
        if (emergencyBn != null) 'emergencyBn': emergencyBn,
      };
}
