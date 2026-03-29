/// ভল্ট বিভাগ — স্থির কী (Firestore/JSON) + বাংলা লেবেল।
const String kVaultCatPassport = 'passport';
const String kVaultCatVisa = 'visa';
const String kVaultCatTrc = 'trc';
const String kVaultCatDriving = 'driving';
const String kVaultCatContract = 'contract';
const String kVaultCatMedical = 'medical';
const String kVaultCatOther = 'other';

const List<(String key, String labelBn)> kVaultCategoryEntries = [
  (kVaultCatPassport, 'পাসপোর্ট'),
  (kVaultCatVisa, 'ভিসা'),
  (kVaultCatTrc, 'রেসিডেন্স পারমিট'),
  (kVaultCatDriving, 'ড্রাইভিং লাইসেন্স'),
  (kVaultCatContract, 'চুক্তি'),
  (kVaultCatMedical, 'মেডিকেল'),
  (kVaultCatOther, 'অন্যান্য'),
];

String vaultCategoryLabelBn(String? key) {
  if (key == null || key.isEmpty) return 'অন্যান্য';
  for (final e in kVaultCategoryEntries) {
    if (e.$1 == key) return e.$2;
  }
  return key;
}

/// পুরনো ভল্ট `documentType` বাংলা স্ট্রিং → কী।
String vaultLegacyDocumentTypeToKey(String? legacy) {
  if (legacy == null || legacy.isEmpty) return kVaultCatOther;
  final t = legacy.trim();
  if (t == 'চুক্তি') return kVaultCatContract;
  if (t == 'রসিদ') return kVaultCatOther;
  if (t == 'স্ক্যান') return kVaultCatOther;
  for (final e in kVaultCategoryEntries) {
    if (e.$2 == t) return e.$1;
  }
  return kVaultCatOther;
}
