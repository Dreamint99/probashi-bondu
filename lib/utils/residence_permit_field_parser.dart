/// রেসিডেন্স পারমিট / TRC টাইপ কার্ডের OCR টেক্সট থেকে হিউরিস্টিক।
class ResidenceOcrFields {
  ResidenceOcrFields({
    this.documentType,
    this.permitId,
    this.fullName,
    this.nationality,
    this.sponsorOrEmployer,
    this.issueDate,
    this.expiryDate,
    this.country,
    this.occupation,
    Set<String>? suggestedFieldKeys,
  }) : suggestedFieldKeys = suggestedFieldKeys ?? {};

  final String? documentType;
  final String? permitId;
  final String? fullName;
  final String? nationality;
  final String? sponsorOrEmployer;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final String? country;
  final String? occupation;
  final Set<String> suggestedFieldKeys;
}

DateTime? _parseDateToken(String t) {
  final iso = DateTime.tryParse(t.trim());
  if (iso != null) return DateTime(iso.year, iso.month, iso.day);
  final d1 = RegExp(r'^(\d{1,2})[./-](\d{1,2})[./-](\d{2,4})$').firstMatch(t.trim());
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
  return null;
}

ResidenceOcrFields parseResidenceOcrText(String raw) {
  final text = raw.replaceAll('\r', '\n');
  final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  final keys = <String>{};
  final upper = text.toUpperCase();

  String? docType;
  if (upper.contains('RESIDENCE') || upper.contains('RESIDENT')) {
    docType = 'রেসিডেন্স পারমিট';
    keys.add('documentType');
  } else if (upper.contains('PERMIT') || upper.contains('IQAMA') || upper.contains('VISA')) {
    docType = upper.contains('WORK') ? 'কাজের পারমিট' : 'পারমিট / ভিসা';
    keys.add('documentType');
  }

  String? permitId;
  for (final re in [
    RegExp(r'\b(?:ID|NO|REF|PERMIT|CARD)[#:\s]*([A-Z0-9]{6,20})\b', caseSensitive: false),
    RegExp(r'\b(\d{9,12})\b'),
    RegExp(r'\b([A-Z]{1,3}\d{6,12})\b'),
  ]) {
    final m = re.firstMatch(text);
    if (m != null) {
      permitId = m.group(1);
      keys.add('permitId');
      break;
    }
  }

  final dates = <DateTime>[];
  for (final m in RegExp(r'\b(\d{1,2}[./-]\d{1,2}[./-]\d{2,4})\b').allMatches(text)) {
    final d = _parseDateToken(m.group(1)!);
    if (d != null) dates.add(d);
  }
  dates.sort();

  DateTime? issue;
  DateTime? expiry;
  if (dates.length >= 2) {
    issue = dates.first;
    expiry = dates.last;
    keys.add('issueDate');
    keys.add('expiryDate');
  } else if (dates.length == 1) {
    expiry = dates.single;
    keys.add('expiryDate');
  }

  final expIdx = upper.indexOf('EXP');
  final valIdx = upper.indexOf('VALID');
  if (expiry == null && (expIdx >= 0 || valIdx >= 0)) {
    final start = expIdx >= 0 ? expIdx : valIdx;
    final slice = text.substring(start.clamp(0, text.length));
    final dm = RegExp(r'(\d{1,2}[./-]\d{1,2}[./-]\d{2,4})').firstMatch(slice);
    if (dm != null) {
      final d = _parseDateToken(dm.group(1)!);
      if (d != null) {
        expiry = d;
        keys.add('expiryDate');
      }
    }
  }

  String? name;
  for (final line in lines) {
    if (line.length < 5 || line.length > 90) continue;
    if (RegExp(r'^\d').hasMatch(line)) continue;
    if (RegExp(r'EMPLOYER|SPONSOR|MINISTRY|GOVERNMENT|PERMIT|CARD', caseSensitive: false).hasMatch(line)) {
      continue;
    }
    if (RegExp(r'^[A-Z][a-z]+(?:\s+[A-Z][a-z]+)+').hasMatch(line)) {
      name = line;
      keys.add('fullName');
      break;
    }
  }

  String? sponsor;
  for (final line in lines) {
    if (RegExp(r'EMPLOYER|SPONSOR|COMPANY', caseSensitive: false).hasMatch(line)) {
      final parts = line.split(RegExp(r'[:#]'));
      if (parts.length > 1) {
        sponsor = parts.sublist(1).join(':').trim();
        if (sponsor.isNotEmpty) keys.add('sponsorOrEmployer');
      }
    }
  }

  String? country;
  if (RegExp(r'\bUAE\b|UNITED ARAB').hasMatch(upper)) {
    country = 'সংযুক্ত আরব আমিরাত';
    keys.add('country');
  } else if (RegExp(r'\bKSA\b|SAUDI').hasMatch(upper)) {
    country = 'সৌদি আরব';
    keys.add('country');
  } else if (RegExp(r'\bQATAR\b|\bQID\b').hasMatch(upper)) {
    country = 'কাতার';
    keys.add('country');
  }

  return ResidenceOcrFields(
    documentType: docType,
    permitId: permitId,
    fullName: name,
    sponsorOrEmployer: sponsor,
    issueDate: issue,
    expiryDate: expiry,
    country: country,
    suggestedFieldKeys: keys,
  );
}
