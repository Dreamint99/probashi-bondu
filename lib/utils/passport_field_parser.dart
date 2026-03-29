/// পাসপোর্ট OCR টেক্সট থেকে সম্ভাব্য ক্ষেত্র বের করা (হিউরিস্টিক + MRZ)।
class PassportOcrFields {
  PassportOcrFields({
    this.fullName,
    this.passportNumber,
    this.dateOfBirth,
    this.expiryDate,
    this.issueDate,
    this.nationality,
    this.gender,
    this.issuingCountry,
    this.mrzRaw,
    Set<String>? suggestedFieldKeys,
  }) : suggestedFieldKeys = suggestedFieldKeys ?? {};

  final String? fullName;
  final String? passportNumber;
  final DateTime? dateOfBirth;
  final DateTime? expiryDate;
  final DateTime? issueDate;
  final String? nationality;
  final String? gender;
  final String? issuingCountry;
  final String? mrzRaw;
  /// যেসব ক্ষেত্র পার্সার ভর করেছে (UI-তে ব্যাজ দেখাতে)।
  final Set<String> suggestedFieldKeys;
}

DateTime? _parseMrzSixDigitDate(String six) {
  if (six.length != 6 || !RegExp(r'^\d{6}$').hasMatch(six)) return null;
  final yy = int.parse(six.substring(0, 2));
  final mm = int.parse(six.substring(2, 4));
  final dd = int.parse(six.substring(4, 6));
  if (mm < 1 || mm > 12 || dd < 1 || dd > 31) return null;
  final pivot = DateTime.now().year % 100;
  final century = yy > pivot + 15 ? 1900 : 2000;
  try {
    return DateTime(century + yy, mm, dd);
  } catch (_) {
    return null;
  }
}

String _normLine(String l) => l.replaceAll(' ', '').toUpperCase();

bool _looksMrzLine(String l) {
  final s = _normLine(l);
  return s.length >= 30 && RegExp(r'^[A-Z0-9<]+$').hasMatch(s);
}

/// MRZ ব্লক খুঁজে বিশ্লেষণ।
PassportOcrFields? _tryMrz(List<String> lines) {
  final mrzCandidates = lines.where(_looksMrzLine).toList();
  if (mrzCandidates.length < 2) return null;

  for (var i = 0; i < mrzCandidates.length - 1; i++) {
    final a = _normLine(mrzCandidates[i]);
    final b = _normLine(mrzCandidates[i + 1]);
    if (a.length < 30 || b.length < 28) continue;

    String? name;
    String? issuerFromMrz;
    if (a.startsWith('P<') && a.length >= 6) {
      issuerFromMrz = a.substring(2, 5);
      final nameZone = a.substring(5);
      final parts = nameZone.split('<<');
      if (parts.isNotEmpty) {
        final sur = parts.first.replaceAll('<', ' ').trim();
        final given = parts.length > 1 ? parts[1].replaceAll('<', ' ').trim() : '';
        if (given.isNotEmpty && sur.isNotEmpty) {
          name = '$given $sur';
        } else if (sur.isNotEmpty) {
          name = sur;
        }
      }
    }

    final line2 = b.length >= 44 ? b : (a.length >= 44 && !a.startsWith('P<') ? a : b);
    if (line2.length < 27) continue;

    try {
      final docRaw = line2.substring(0, 9);
      final docNum = docRaw.replaceAll('<', '').trim();
      if (docNum.length < 6) continue;
      final nat = line2.length >= 13 ? line2.substring(10, 13).replaceAll('<', '') : null;
      final dob = line2.length >= 19 ? _parseMrzSixDigitDate(line2.substring(13, 19)) : null;
      final sex = line2.length >= 21 ? line2.substring(20, 21) : null;
      final exp = line2.length >= 27 ? _parseMrzSixDigitDate(line2.substring(21, 27)) : null;

      final g = (sex == 'M' || sex == 'F') ? (sex == 'M' ? 'পুরুষ' : 'মহিলা') : null;
      final mrzBlock = '${mrzCandidates[i]}\n${mrzCandidates[i + 1]}';

      final keys = <String>{
        'passportNumber',
        if (name != null) 'fullName',
        if (dob != null) 'dateOfBirth',
        if (exp != null) 'expiryDate',
        if (nat != null && nat.length == 3) 'nationality',
        if (g != null) 'gender',
        if (issuerFromMrz != null) 'issuingCountry',
        'mrzRaw',
      };

      return PassportOcrFields(
        fullName: name,
        passportNumber: docNum,
        dateOfBirth: dob,
        expiryDate: exp,
        nationality: nat,
        gender: g,
        issuingCountry: issuerFromMrz,
        mrzRaw: mrzBlock,
        suggestedFieldKeys: keys,
      );
    } catch (_) {
      continue;
    }
  }
  return null;
}

DateTime? _tryParseFlexibleDate(String token) {
  final t = token.trim();
  if (t.isEmpty) return null;
  final iso = DateTime.tryParse(t);
  if (iso != null) return DateTime(iso.year, iso.month, iso.day);

  final d1 = RegExp(r'^(\d{1,2})[./-](\d{1,2})[./-](\d{2,4})$').firstMatch(t);
  if (d1 != null) {
    var dd = int.tryParse(d1.group(1)!);
    var mm = int.tryParse(d1.group(2)!);
    var yy = int.tryParse(d1.group(3)!);
    if (dd == null || mm == null || yy == null) return null;
    if (yy < 100) yy += yy > 30 ? 1900 : 2000;
    try {
      return DateTime(yy, mm, dd);
    } catch (_) {
      return null;
    }
  }

  final d2 = RegExp(
    r'(\d{1,2})\s+(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+(\d{4})',
    caseSensitive: false,
  ).firstMatch(t);
  if (d2 != null) {
    const months = {'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6, 'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12};
    final dd = int.tryParse(d2.group(1)!);
    final mo = months[d2.group(2)!.toLowerCase().substring(0, 3)];
    final yy = int.tryParse(d2.group(3)!);
    if (dd != null && mo != null && yy != null) {
      try {
        return DateTime(yy, mo, dd);
      } catch (_) {}
    }
  }
  return null;
}

final RegExp _passportNumRe = RegExp(r'\b([A-Z]{1,2}\d{6,9}|[A-Z]\d{7,8})\b', caseSensitive: false);

PassportOcrFields parsePassportOcrText(String raw) {
  final text = raw.replaceAll('\r', '\n');
  final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

  final mrz = _tryMrz(lines);
  if (mrz != null) return mrz;

  final upper = text.toUpperCase();
  final keys = <String>{};

  String? passportNumber;
  final mNum = _passportNumRe.firstMatch(upper);
  if (mNum != null) {
    passportNumber = mNum.group(1);
    keys.add('passportNumber');
  }

  final dateCandidates = <DateTime>[];
  for (final re in [
    RegExp(r'\b(\d{1,2}[./-]\d{1,2}[./-]\d{2,4})\b'),
    RegExp(r'\b(\d{1,2}\s+(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{4})\b', caseSensitive: false),
  ]) {
    for (final m in re.allMatches(text)) {
      final d = _tryParseFlexibleDate(m.group(1)!);
      if (d != null) dateCandidates.add(d);
    }
  }
  dateCandidates.sort();

  DateTime? dob;
  DateTime? expiry;
  if (dateCandidates.length >= 2) {
    dob = dateCandidates.first;
    expiry = dateCandidates.last;
    if (dob.isAfter(expiry)) {
      expiry = dateCandidates[dateCandidates.length - 2];
    }
    keys.add('dateOfBirth');
    keys.add('expiryDate');
  } else if (dateCandidates.length == 1) {
    final d = dateCandidates.single;
    final now = DateTime.now();
    if (d.isBefore(now)) {
      dob = d;
      keys.add('dateOfBirth');
    } else {
      expiry = d;
      keys.add('expiryDate');
    }
  }

  String? name;
  for (final line in lines) {
    final l = line.trim();
    if (l.length < 5 || l.length > 80) continue;
    if (RegExp(r'^\d').hasMatch(l)) continue;
    if (l.contains('@')) continue;
    if (RegExp(r'PASSPORT|REPUBLIC|BANGLADESH|GOVERNMENT|TYPE|SURNAME|GIVEN', caseSensitive: false).hasMatch(l)) {
      continue;
    }
    if (RegExp(r'^[A-Z][a-z]+(?:\s+[A-Z][a-z]+)+').hasMatch(l)) {
      name = l;
      keys.add('fullName');
      break;
    }
  }

  String? nationality;
  if (RegExp(r'\bBGD\b|\bBD\b', caseSensitive: false).hasMatch(upper)) {
    nationality = 'BGD';
    keys.add('nationality');
  }

  return PassportOcrFields(
    fullName: name,
    passportNumber: passportNumber,
    dateOfBirth: dob,
    expiryDate: expiry,
    nationality: nationality,
    suggestedFieldKeys: keys,
  );
}
