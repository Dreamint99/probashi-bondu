import 'package:probashi_bondu/models/embassy_record.dart';

/// বাংলায় শেয়ার টেক্সট (ইংরেজি মিশ্রণ এড়িয়ে যতটা সম্ভব)।
String embassyShareTextBn(EmbassyRecord e) {
  final buf = StringBuffer()
    ..writeln(e.nameBn)
    ..writeln('${e.countryBn} · ${e.cityBn}')
    ..writeln('ঠিকানা: ${e.addressBn}');
  if (e.phone != null && e.phone!.trim().isNotEmpty) {
    buf.writeln('ফোন: ${e.phone}');
  }
  if (e.email != null && e.email!.trim().isNotEmpty) {
    buf.writeln('ইমেইল: ${e.email}');
  }
  if (e.hoursBn != null && e.hoursBn!.trim().isNotEmpty) {
    buf.writeln('সময়: ${e.hoursBn}');
  }
  if (e.emergencyBn != null && e.emergencyBn!.trim().isNotEmpty) {
    buf.writeln('জরুরি: ${e.emergencyBn}');
  }
  if (e.mapUrl != null && e.mapUrl!.trim().isNotEmpty) {
    buf.writeln('মানচিত্র: ${e.mapUrl}');
  }
  buf.writeln('— প্রবাসী বন্ধু');
  return buf.toString();
}
