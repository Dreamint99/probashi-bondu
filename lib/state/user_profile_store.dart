import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:probashi_bondu/data/countries_data.dart';
import 'package:probashi_bondu/models/user_profile.dart';
import 'package:probashi_bondu/services/documents_service.dart';
import 'package:probashi_bondu/services/profile_firestore_service.dart';
import 'package:probashi_bondu/utils/firebase_error_messages_bn.dart';

enum ProfileWizardStep {
  fullName,
  dateOfBirth,
  gender,
  currentCountry,
  nationality,
  district,
  religion,
  firstArrival,
  lastVisitHome,
  plannedNext,
  jobTitle,
  salary,
  remittance,
}

class UserProfileStore extends ChangeNotifier {
  UserProfileStore() {
    _init();
  }

  static const _kProfile = 'pb_user_profile_v1';
  static const _kDraft = 'pb_profile_draft_v1';
  static const _kStep = 'pb_wizard_step_v1';
  static const _kAuthSkip = 'pb_auth_onboarding_skipped_v1';

  UserProfile? savedProfile;
  UserProfile draft = UserProfile();
  int wizardStepIndex = 0;
  /// উইজার্ড স্লাইড দিক: 1 = এগিয়ে, -1 = পিছনে
  int wizardAnimSign = 1;
  bool _loaded = false;

  /// লগইন-পরবর্তী উইজার্ড স্কিপ (হোমে যেতে)।
  bool authOnboardingSkipped = false;

  Future<void> _init() async {
    final p = await SharedPreferences.getInstance();
    authOnboardingSkipped = p.getBool(_kAuthSkip) ?? false;
    final pj = p.getString(_kProfile);
    if (pj != null && pj.isNotEmpty) {
      try {
        savedProfile = UserProfile.decode(pj);
      } catch (_) {}
    }
    final dj = p.getString(_kDraft);
    if (dj != null && dj.isNotEmpty) {
      try {
        draft = UserProfile.decode(dj);
      } catch (_) {}
    }
    wizardStepIndex = p.getInt(_kStep) ?? 0;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setAuthOnboardingSkipped(bool v) async {
    authOnboardingSkipped = v;
    final p = await SharedPreferences.getInstance();
    if (v) {
      await p.setBool(_kAuthSkip, true);
    } else {
      await p.remove(_kAuthSkip);
    }
    notifyListeners();
  }

  /// লগআউট বা অ্যাকাউন্ট বদলে সেশন মুছে ফেলা।
  Future<void> resetSession() async {
    savedProfile = null;
    draft = UserProfile();
    wizardStepIndex = 0;
    wizardAnimSign = 1;
    authOnboardingSkipped = false;
    final p = await SharedPreferences.getInstance();
    await p.remove(_kProfile);
    await p.remove(_kDraft);
    await p.remove(_kStep);
    await p.remove(_kAuthSkip);
    notifyListeners();
  }

  /// ক্লাউড হাইড্রেশন ব্যর্থ হলে বার্তা (UI-তে রিট্রাই)।
  String? lastHydrateErrorMessage;

  /// Firestore থেকে প্রোফাইল টেনে লোকালে সংরক্ষণ।
  /// `false` = নেটওয়ার্ক/নিয়ম/কনফিগ ত্রুটি (লোকাল ক্যাশ অপরিবর্তিত)।
  Future<bool> hydrateFromFirestore() async {
    lastHydrateErrorMessage = null;
    try {
      final remote = await ProfileFirestoreService.instance
          .fetchProfileIfReady()
          .timeout(
            const Duration(seconds: 25),
            onTimeout: () => throw TimeoutException('hydrate-timeout'),
          );
      if (remote != null) {
        savedProfile = remote;
        await _persistProfile();
      }
      notifyListeners();
      return true;
    } on TimeoutException catch (e, st) {
      debugPrint('hydrateFromFirestore timeout: $e\n$st');
      lastHydrateErrorMessage = 'সংযোগ ধীর বা সময় শেষ। আবার চেষ্টা করুন।';
      notifyListeners();
      return false;
    } catch (e, st) {
      debugPrint('hydrateFromFirestore: $e\n$st');
      lastHydrateErrorMessage = firebaseErrorMessageBn(e);
      notifyListeners();
      return false;
    }
  }

  /// পাসপোর্ট ফ্লো থেকে প্রোফাইল + ক্লাউড আপডেট (লোকাল সবসময়)।
  Future<void> applyPassportDocument({
    required DateTime expiryDate,
    required String nameOnPassport,
    required String passportNumber,
    required DateTime dateOfBirthOnPassport,
    String? storageUrl,
    String? storagePath,
    String? fileName,
    String? nationalityOnDocument,
    String? genderOnDocument,
    DateTime? issueDate,
    String? issuingCountry,
    String? mrzRaw,
    String? documentNotes,
  }) async {
    final base = savedProfile ?? UserProfile();
    base
      ..passportExpiry = expiryDate
      ..passportNameOnDocument = nameOnPassport.trim()
      ..passportNumber = passportNumber.trim()
      ..passportDateOfBirth = dateOfBirthOnPassport
      ..passportStorageUrl = storageUrl ?? base.passportStorageUrl
      ..passportStoragePath = storagePath ?? base.passportStoragePath
      ..passportFileName = fileName ?? base.passportFileName;
    if (nationalityOnDocument != null) base.passportNationalityOnDocument = nationalityOnDocument.trim();
    if (genderOnDocument != null) base.passportGenderOnDocument = genderOnDocument.trim();
    if (issueDate != null) base.passportIssueDate = issueDate;
    if (issuingCountry != null) base.passportIssuingCountry = issuingCountry.trim();
    if (mrzRaw != null) base.passportMrzRaw = mrzRaw;
    if (documentNotes != null) base.passportDocumentNotes = documentNotes.trim();
    savedProfile = base;
    await _persistProfile();
    await ProfileFirestoreService.instance.pushIfReady(base);
    notifyListeners();
  }

  /// TRC / রেসিডেন্সি মেটাডেটা সংরক্ষণ।
  Future<void> applyTrcDocument({
    required DateTime expiryDate,
    required String title,
    String? reference,
    String? storageUrl,
    String? storagePath,
    String? fileName,
    String? documentType,
    String? fullNameOnDocument,
    String? nationalityOnDocument,
    String? sponsorOrEmployer,
    DateTime? issueDate,
    String? country,
    String? occupation,
    String? documentNotes,
  }) async {
    final base = savedProfile ?? UserProfile();
    final refTrim = reference?.trim();
    base
      ..trcExpiry = expiryDate
      ..trcTitle = title.trim().isEmpty ? base.trcTitle : title.trim()
      ..trcReference = (refTrim == null || refTrim.isEmpty) ? null : refTrim;
    if (storageUrl != null) base.trcStorageUrl = storageUrl;
    if (storagePath != null) base.trcStoragePath = storagePath;
    if (fileName != null) base.trcFileName = fileName;
    if (documentType != null) base.trcDocumentType = documentType.trim();
    if (fullNameOnDocument != null) base.trcFullNameOnDocument = fullNameOnDocument.trim();
    if (nationalityOnDocument != null) base.trcNationalityOnDocument = nationalityOnDocument.trim();
    if (sponsorOrEmployer != null) base.trcSponsorOrEmployer = sponsorOrEmployer.trim();
    if (issueDate != null) base.trcIssueDate = issueDate;
    if (country != null) base.trcCountry = country.trim();
    if (occupation != null) base.trcOccupation = occupation.trim();
    if (documentNotes != null) base.trcDocumentNotes = documentNotes.trim();
    savedProfile = base;
    await _persistProfile();
    await ProfileFirestoreService.instance.pushIfReady(base);
    notifyListeners();
  }

  /// পাসপোর্ট নথি ও মেটাডেটা সরান (লোকাল + ক্লাউড প্রোফাইল)।
  Future<void> clearPassportDocument({String? storagePathToDelete}) async {
    await DocumentsService.instance.deletePassportDocument(storagePath: storagePathToDelete);
    final base = savedProfile ?? UserProfile();
    base
      ..passportExpiry = null
      ..passportNumber = null
      ..passportNameOnDocument = null
      ..passportDateOfBirth = null
      ..passportStorageUrl = null
      ..passportStoragePath = null
      ..passportFileName = null
      ..passportNationalityOnDocument = null
      ..passportGenderOnDocument = null
      ..passportIssueDate = null
      ..passportIssuingCountry = null
      ..passportMrzRaw = null
      ..passportDocumentNotes = null;
    savedProfile = base;
    await _persistProfile();
    await ProfileFirestoreService.instance.pushIfReady(base);
    notifyListeners();
  }

  /// TRC নথি ও মেটাডেটা সরান।
  Future<void> clearTrcDocument({String? storagePathToDelete}) async {
    await DocumentsService.instance.deleteTrcDocument(storagePath: storagePathToDelete);
    final base = savedProfile ?? UserProfile();
    base
      ..trcExpiry = null
      ..trcTitle = null
      ..trcReference = null
      ..trcStorageUrl = null
      ..trcStoragePath = null
      ..trcFileName = null
      ..trcDocumentType = null
      ..trcFullNameOnDocument = null
      ..trcNationalityOnDocument = null
      ..trcSponsorOrEmployer = null
      ..trcIssueDate = null
      ..trcCountry = null
      ..trcOccupation = null
      ..trcDocumentNotes = null;
    savedProfile = base;
    await _persistProfile();
    await ProfileFirestoreService.instance.pushIfReady(base);
    notifyListeners();
  }

  bool get isReady => _loaded;

  List<ProfileWizardStep> get activeSteps {
    final s = <ProfileWizardStep>[
      ProfileWizardStep.fullName,
      ProfileWizardStep.dateOfBirth,
      ProfileWizardStep.gender,
      ProfileWizardStep.currentCountry,
      ProfileWizardStep.nationality,
    ];
    if (isBangladeshNationality(draft.nationality)) {
      s.add(ProfileWizardStep.district);
    }
    s.addAll([
      ProfileWizardStep.religion,
      ProfileWizardStep.firstArrival,
      ProfileWizardStep.lastVisitHome,
      ProfileWizardStep.plannedNext,
      ProfileWizardStep.jobTitle,
      ProfileWizardStep.salary,
      ProfileWizardStep.remittance,
    ]);
    return s;
  }

  ProfileWizardStep? get currentStep {
    final steps = activeSteps;
    if (steps.isEmpty) return null;
    if (wizardStepIndex >= steps.length) return steps.last;
    if (wizardStepIndex < 0) return steps.first;
    return steps[wizardStepIndex];
  }

  void _clampStep() {
    final steps = activeSteps;
    if (wizardStepIndex >= steps.length) {
      wizardStepIndex = steps.length - 1;
    }
    if (wizardStepIndex < 0) wizardStepIndex = 0;
  }

  Future<void> _persistDraft() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kDraft, UserProfile.encode(draft));
    await p.setInt(_kStep, wizardStepIndex);
  }

  Future<void> _persistProfile() async {
    final p = await SharedPreferences.getInstance();
    if (savedProfile != null) {
      await p.setString(_kProfile, UserProfile.encode(savedProfile!));
    }
  }

  Future<void> startFreshWizard() async {
    draft = UserProfile();
    wizardStepIndex = 0;
    wizardAnimSign = 1;
    await _persistDraft();
    notifyListeners();
  }

  Future<void> resumeWizard() async {
    _clampStep();
    await _persistDraft();
    notifyListeners();
  }

  /// সংরক্ষিত প্রোফাইল থেকে উইজার্ড সম্পাদনা
  Future<void> prepareEditFromSaved() async {
    if (savedProfile != null) {
      draft = savedProfile!.copy();
      wizardStepIndex = 0;
      wizardAnimSign = 1;
      await _persistDraft();
    }
    notifyListeners();
  }

  void touchDraft() {
    notifyListeners();
    _persistDraft();
  }

  /// জাতীয়তা বদলালে স্টেপ লিস্ট ছোট/বড় হতে পারে
  void onNationalityChanged() {
    _clampStep();
    notifyListeners();
    _persistDraft();
  }

  Future<void> nextStep() async {
    final steps = activeSteps;
    if (wizardStepIndex < steps.length - 1) {
      wizardAnimSign = 1;
      wizardStepIndex++;
      await _persistDraft();
      notifyListeners();
    }
  }

  Future<void> previousStep() async {
    if (wizardStepIndex > 0) {
      wizardAnimSign = -1;
      wizardStepIndex--;
      await _persistDraft();
      notifyListeners();
    }
  }

  /// ফর্ম/এডিট স্ক্রিন থেকে সম্পূর্ণ প্রোফাইল সংরক্ষণ (লোকাল + ক্লাউড)।
  Future<void> saveProfile(UserProfile next) async {
    savedProfile = next;
    await _persistProfile();
    await ProfileFirestoreService.instance.pushIfReady(next);
    notifyListeners();
  }

  Future<void> submitWizard() async {
    final prev = savedProfile;
    final next = draft.copy();
    if (prev != null) {
      next
        ..tripsHomeCount = prev.tripsHomeCount
        ..totalRemittanceBdt = prev.totalRemittanceBdt
        ..passportExpiry = prev.passportExpiry
        ..trcExpiry = prev.trcExpiry
        ..passportNumber = prev.passportNumber
        ..passportNameOnDocument = prev.passportNameOnDocument
        ..passportDateOfBirth = prev.passportDateOfBirth
        ..passportStorageUrl = prev.passportStorageUrl
        ..passportStoragePath = prev.passportStoragePath
        ..passportFileName = prev.passportFileName
        ..trcTitle = prev.trcTitle
        ..trcReference = prev.trcReference
        ..trcStorageUrl = prev.trcStorageUrl
        ..trcStoragePath = prev.trcStoragePath
        ..trcFileName = prev.trcFileName;
    }
    savedProfile = next;
    await _persistProfile();
    await ProfileFirestoreService.instance.pushIfReady(savedProfile!);
    final p = await SharedPreferences.getInstance();
    await p.remove(_kDraft);
    await p.remove(_kStep);
    draft = UserProfile();
    wizardStepIndex = 0;
    notifyListeners();
  }

  /// যাচাই: বর্তমান ধাপে যেতে পারবে কি না
  String? validateCurrentStep() {
    final step = currentStep;
    if (step == null) return 'অজানা ত্রুটি';
    switch (step) {
      case ProfileWizardStep.fullName:
        return draft.fullName.trim().isEmpty ? 'আপনার নাম লিখুন' : null;
      case ProfileWizardStep.dateOfBirth:
        return draft.dateOfBirth == null ? 'জন্মতারিখ নির্বাচন করুন' : null;
      case ProfileWizardStep.gender:
        return (draft.gender == null || draft.gender!.isEmpty) ? 'লিঙ্গ নির্বাচন করুন' : null;
      case ProfileWizardStep.currentCountry:
        return (draft.currentCountry == null || draft.currentCountry!.isEmpty)
            ? 'বর্তমান দেশ নির্বাচন করুন'
            : null;
      case ProfileWizardStep.nationality:
        return (draft.nationality == null || draft.nationality!.isEmpty) ? 'জাতীয়তা নির্বাচন করুন' : null;
      case ProfileWizardStep.district:
        return (draft.district == null || draft.district!.isEmpty) ? 'জেলা নির্বাচন করুন' : null;
      case ProfileWizardStep.religion:
        return (draft.religion == null || draft.religion!.isEmpty) ? 'ধর্ম নির্বাচন করুন' : null;
      case ProfileWizardStep.firstArrival:
        return draft.firstArrivalAbroad == null ? 'তারিখ নির্বাচন করুন' : null;
      case ProfileWizardStep.lastVisitHome:
        return draft.lastVisitHome == null ? 'তারিখ নির্বাচন করুন' : null;
      case ProfileWizardStep.plannedNext:
        return null;
      case ProfileWizardStep.jobTitle:
        return draft.jobTitle.trim().isEmpty ? 'চাকরির নাম লিখুন' : null;
      case ProfileWizardStep.salary:
      case ProfileWizardStep.remittance:
        return null;
    }
  }

  static String motivationLine(int stepIndex, int total) {
    if (total <= 0) return '';
    if (stepIndex == 0) return 'চলুন শুরু করি—মাত্র কয়েক মিনিট';
    final r = (stepIndex + 1) / total;
    if (r < 0.38) return 'একদম স্মুথ—এভাবেই এগিয়ে যান';
    if (r < 0.72) return 'আর একটু বাকি…';
    if (r < 0.92) return 'দারুণ! আপনি প্রায় শেষ করে ফেলেছেন';
    return 'শেষ ধাপ—এরপর আপনার ড্যাশবোর্ড জীবন্ত হয়ে উঠবে';
  }
}
