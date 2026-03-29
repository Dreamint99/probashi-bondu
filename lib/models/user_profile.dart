import 'dart:convert';

/// সম্পূর্ণ প্রোফাইল + উইজার্ড ড্রাফট (একই স্ট্রাকচার)
class UserProfile {
  UserProfile({
    this.fullName = '',
    this.dateOfBirth,
    this.gender,
    this.currentCountry,
    this.nationality,
    this.district,
    this.religion,
    this.firstArrivalAbroad,
    this.lastVisitHome,
    this.plannedNextMove,
    this.jobTitle = '',
    this.monthlySalary,
    this.remittanceLastMonthBdt,
    this.tripsHomeCount = 0,
    this.totalRemittanceBdt = 0,
    this.passportExpiry,
    this.trcExpiry,
    this.passportNumber,
    this.passportNameOnDocument,
    this.passportDateOfBirth,
    this.passportStorageUrl,
    this.passportStoragePath,
    this.passportFileName,
    this.trcTitle,
    this.trcReference,
    this.trcStorageUrl,
    this.trcStoragePath,
    this.trcFileName,
    this.passportNationalityOnDocument,
    this.passportGenderOnDocument,
    this.passportIssueDate,
    this.passportIssuingCountry,
    this.passportMrzRaw,
    this.passportDocumentNotes,
    this.trcDocumentType,
    this.trcFullNameOnDocument,
    this.trcNationalityOnDocument,
    this.trcSponsorOrEmployer,
    this.trcIssueDate,
    this.trcCountry,
    this.trcOccupation,
    this.trcDocumentNotes,
  });

  String fullName;
  DateTime? dateOfBirth;
  String? gender;
  String? currentCountry;
  String? nationality;
  String? district;
  String? religion;
  DateTime? firstArrivalAbroad;
  DateTime? lastVisitHome;
  DateTime? plannedNextMove;
  String jobTitle;
  double? monthlySalary;
  double? remittanceLastMonthBdt;
  int tripsHomeCount;
  double totalRemittanceBdt;
  DateTime? passportExpiry;
  DateTime? trcExpiry;

  /// পাসপোর্ট ডকুমেন্ট (ম্যানুয়াল / ভবিষ্যৎ OCR)
  String? passportNumber;
  String? passportNameOnDocument;
  DateTime? passportDateOfBirth;
  String? passportStorageUrl;
  String? passportStoragePath;
  String? passportFileName;

  /// TRC / রেসিডেন্সি
  String? trcTitle;
  String? trcReference;
  String? trcStorageUrl;
  String? trcStoragePath;
  String? trcFileName;

  /// পাসপোর্ট — OCR/হাতে (প্রোফাইলে সংক্ষিপ্ত সংরক্ষণ)
  String? passportNationalityOnDocument;
  String? passportGenderOnDocument;
  DateTime? passportIssueDate;
  String? passportIssuingCountry;
  String? passportMrzRaw;
  String? passportDocumentNotes;

  /// TRC — অতিরিক্ত ক্ষেত্র
  String? trcDocumentType;
  String? trcFullNameOnDocument;
  String? trcNationalityOnDocument;
  String? trcSponsorOrEmployer;
  DateTime? trcIssueDate;
  String? trcCountry;
  String? trcOccupation;
  String? trcDocumentNotes;

  bool get hasMinimumProfile =>
      fullName.trim().isNotEmpty &&
      dateOfBirth != null &&
      gender != null &&
      currentCountry != null &&
      nationality != null &&
      religion != null &&
      firstArrivalAbroad != null &&
      lastVisitHome != null &&
      jobTitle.trim().isNotEmpty;

  UserProfile copy() {
    return UserProfile(
      fullName: fullName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      currentCountry: currentCountry,
      nationality: nationality,
      district: district,
      religion: religion,
      firstArrivalAbroad: firstArrivalAbroad,
      lastVisitHome: lastVisitHome,
      plannedNextMove: plannedNextMove,
      jobTitle: jobTitle,
      monthlySalary: monthlySalary,
      remittanceLastMonthBdt: remittanceLastMonthBdt,
      tripsHomeCount: tripsHomeCount,
      totalRemittanceBdt: totalRemittanceBdt,
      passportExpiry: passportExpiry,
      trcExpiry: trcExpiry,
      passportNumber: passportNumber,
      passportNameOnDocument: passportNameOnDocument,
      passportDateOfBirth: passportDateOfBirth,
      passportStorageUrl: passportStorageUrl,
      passportStoragePath: passportStoragePath,
      passportFileName: passportFileName,
      trcTitle: trcTitle,
      trcReference: trcReference,
      trcStorageUrl: trcStorageUrl,
      trcStoragePath: trcStoragePath,
      trcFileName: trcFileName,
      passportNationalityOnDocument: passportNationalityOnDocument,
      passportGenderOnDocument: passportGenderOnDocument,
      passportIssueDate: passportIssueDate,
      passportIssuingCountry: passportIssuingCountry,
      passportMrzRaw: passportMrzRaw,
      passportDocumentNotes: passportDocumentNotes,
      trcDocumentType: trcDocumentType,
      trcFullNameOnDocument: trcFullNameOnDocument,
      trcNationalityOnDocument: trcNationalityOnDocument,
      trcSponsorOrEmployer: trcSponsorOrEmployer,
      trcIssueDate: trcIssueDate,
      trcCountry: trcCountry,
      trcOccupation: trcOccupation,
      trcDocumentNotes: trcDocumentNotes,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'gender': gender,
        'currentCountry': currentCountry,
        'nationality': nationality,
        'district': district,
        'religion': religion,
        'firstArrivalAbroad': firstArrivalAbroad?.toIso8601String(),
        'lastVisitHome': lastVisitHome?.toIso8601String(),
        'plannedNextMove': plannedNextMove?.toIso8601String(),
        'jobTitle': jobTitle,
        'monthlySalary': monthlySalary,
        'remittanceLastMonthBdt': remittanceLastMonthBdt,
        'tripsHomeCount': tripsHomeCount,
        'totalRemittanceBdt': totalRemittanceBdt,
        'passportExpiry': passportExpiry?.toIso8601String(),
        'trcExpiry': trcExpiry?.toIso8601String(),
        'passportNumber': passportNumber,
        'passportNameOnDocument': passportNameOnDocument,
        'passportDateOfBirth': passportDateOfBirth?.toIso8601String(),
        'passportStorageUrl': passportStorageUrl,
        'passportStoragePath': passportStoragePath,
        'passportFileName': passportFileName,
        'trcTitle': trcTitle,
        'trcReference': trcReference,
        'trcStorageUrl': trcStorageUrl,
        'trcStoragePath': trcStoragePath,
        'trcFileName': trcFileName,
        'passportNationalityOnDocument': passportNationalityOnDocument,
        'passportGenderOnDocument': passportGenderOnDocument,
        'passportIssueDate': passportIssueDate?.toIso8601String(),
        'passportIssuingCountry': passportIssuingCountry,
        'passportMrzRaw': passportMrzRaw,
        'passportDocumentNotes': passportDocumentNotes,
        'trcDocumentType': trcDocumentType,
        'trcFullNameOnDocument': trcFullNameOnDocument,
        'trcNationalityOnDocument': trcNationalityOnDocument,
        'trcSponsorOrEmployer': trcSponsorOrEmployer,
        'trcIssueDate': trcIssueDate?.toIso8601String(),
        'trcCountry': trcCountry,
        'trcOccupation': trcOccupation,
        'trcDocumentNotes': trcDocumentNotes,
      };

  static UserProfile fromJson(Map<String, dynamic> j) {
    DateTime? p(String? k) {
      final s = j[k] as String?;
      if (s == null || s.isEmpty) return null;
      return DateTime.tryParse(s);
    }

    return UserProfile(
      fullName: j['fullName'] as String? ?? '',
      dateOfBirth: p('dateOfBirth'),
      gender: j['gender'] as String?,
      currentCountry: j['currentCountry'] as String?,
      nationality: j['nationality'] as String?,
      district: j['district'] as String?,
      religion: j['religion'] as String?,
      firstArrivalAbroad: p('firstArrivalAbroad'),
      lastVisitHome: p('lastVisitHome'),
      plannedNextMove: p('plannedNextMove'),
      jobTitle: j['jobTitle'] as String? ?? '',
      monthlySalary: (j['monthlySalary'] as num?)?.toDouble(),
      remittanceLastMonthBdt: (j['remittanceLastMonthBdt'] as num?)?.toDouble(),
      tripsHomeCount: (j['tripsHomeCount'] as num?)?.toInt() ?? 0,
      totalRemittanceBdt: (j['totalRemittanceBdt'] as num?)?.toDouble() ?? 0,
      passportExpiry: p('passportExpiry'),
      trcExpiry: p('trcExpiry'),
      passportNumber: j['passportNumber'] as String?,
      passportNameOnDocument: j['passportNameOnDocument'] as String?,
      passportDateOfBirth: p('passportDateOfBirth'),
      passportStorageUrl: j['passportStorageUrl'] as String?,
      passportStoragePath: j['passportStoragePath'] as String?,
      passportFileName: j['passportFileName'] as String?,
      trcTitle: j['trcTitle'] as String?,
      trcReference: j['trcReference'] as String?,
      trcStorageUrl: j['trcStorageUrl'] as String?,
      trcStoragePath: j['trcStoragePath'] as String?,
      trcFileName: j['trcFileName'] as String?,
      passportNationalityOnDocument: j['passportNationalityOnDocument'] as String?,
      passportGenderOnDocument: j['passportGenderOnDocument'] as String?,
      passportIssueDate: p('passportIssueDate'),
      passportIssuingCountry: j['passportIssuingCountry'] as String?,
      passportMrzRaw: j['passportMrzRaw'] as String?,
      passportDocumentNotes: j['passportDocumentNotes'] as String?,
      trcDocumentType: j['trcDocumentType'] as String?,
      trcFullNameOnDocument: j['trcFullNameOnDocument'] as String?,
      trcNationalityOnDocument: j['trcNationalityOnDocument'] as String?,
      trcSponsorOrEmployer: j['trcSponsorOrEmployer'] as String?,
      trcIssueDate: p('trcIssueDate'),
      trcCountry: j['trcCountry'] as String?,
      trcOccupation: j['trcOccupation'] as String?,
      trcDocumentNotes: j['trcDocumentNotes'] as String?,
    );
  }

  static String encode(UserProfile p) => jsonEncode(p.toJson());
  static UserProfile decode(String s) => fromJson(jsonDecode(s) as Map<String, dynamic>);
}
