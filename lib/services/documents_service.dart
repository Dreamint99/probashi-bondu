import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';

/// পাসপোর্ট / TRC: Storage আপলোড + `users/{uid}/documents/{passport|trc}` মেটাডেটা।
class DocumentsService {
  DocumentsService._();
  static final DocumentsService instance = DocumentsService._();

  bool get _canUseCloud =>
      FirebaseBootstrap.instance.isReady && Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static String? mimeFromExtension(String? ext) {
    if (ext == null) return null;
    switch (ext.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return null;
    }
  }

  /// আপলোড + ডাউনলোড URL। [onProgress] ০.০–১.০।
  Future<({String path, String url})?> uploadUserFile({
    required Uint8List bytes,
    required String logicalFolder,
    required String fileName,
    String? contentType,
    void Function(double progress)? onProgress,
  }) async {
    if (!_canUseCloud) return null;
    final uid = _uid;
    if (uid == null || bytes.isEmpty) return null;
    final safeName = fileName.replaceAll(RegExp(r'[/\\]'), '_');
    final path = 'users/$uid/$logicalFolder/${DateTime.now().millisecondsSinceEpoch}_$safeName';
    final ref = FirebaseStorage.instance.ref(path);
    final meta = SettableMetadata(contentType: contentType);
    final task = ref.putData(bytes, meta);
    if (onProgress != null) {
      task.snapshotEvents.listen((s) {
        final t = s.totalBytes;
        if (t > 0) onProgress(s.bytesTransferred / t);
      });
    }
    await task;
    final url = await ref.getDownloadURL();
    return (path: path, url: url);
  }

  Future<void> savePassportDocumentRecord({
    required String fullNameOnPassport,
    required String passportNumber,
    required DateTime dateOfBirth,
    required DateTime expiryDate,
    String? storageUrl,
    String? storagePath,
    String? fileName,
    String? mimeType,
    String? nationality,
    String? gender,
    DateTime? issueDate,
    String? issuingCountry,
    String? mrzRaw,
    String? notes,
  }) async {
    if (!_canUseCloud) return;
    final uid = _uid;
    if (uid == null) return;
    final data = <String, dynamic>{
      'type': 'passport',
      'fullNameOnPassport': fullNameOnPassport,
      'passportNumber': passportNumber,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (storageUrl != null) data['storageUrl'] = storageUrl;
    if (storagePath != null) data['storagePath'] = storagePath;
    if (fileName != null) data['fileName'] = fileName;
    if (mimeType != null) data['mimeType'] = mimeType;
    if (nationality != null) data['nationality'] = nationality;
    if (gender != null) data['gender'] = gender;
    if (issueDate != null) data['issueDate'] = issueDate.toIso8601String();
    if (issuingCountry != null) data['issuingCountry'] = issuingCountry;
    if (mrzRaw != null) data['mrzRaw'] = mrzRaw;
    if (notes != null) data['notes'] = notes;

    await FirebaseFirestore.instance.collection('users').doc(uid).collection('documents').doc('passport').set(
          data,
          SetOptions(merge: true),
        );
  }

  Future<void> saveTrcDocumentRecord({
    required String title,
    String? reference,
    required DateTime expiryDate,
    String? storageUrl,
    String? storagePath,
    String? fileName,
    String? mimeType,
    String? documentType,
    String? fullNameOnDocument,
    String? nationality,
    String? sponsorOrEmployer,
    DateTime? issueDate,
    String? country,
    String? occupation,
    String? notes,
  }) async {
    if (!_canUseCloud) return;
    final uid = _uid;
    if (uid == null) return;
    final data = <String, dynamic>{
      'type': 'trc',
      'title': title,
      'expiryDate': expiryDate.toIso8601String(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (reference != null) data['reference'] = reference;
    if (storageUrl != null) data['storageUrl'] = storageUrl;
    if (storagePath != null) data['storagePath'] = storagePath;
    if (fileName != null) data['fileName'] = fileName;
    if (mimeType != null) data['mimeType'] = mimeType;
    if (documentType != null) data['documentType'] = documentType;
    if (fullNameOnDocument != null) data['fullNameOnDocument'] = fullNameOnDocument;
    if (nationality != null) data['nationality'] = nationality;
    if (sponsorOrEmployer != null) data['sponsorOrEmployer'] = sponsorOrEmployer;
    if (issueDate != null) data['issueDate'] = issueDate.toIso8601String();
    if (country != null) data['country'] = country;
    if (occupation != null) data['occupation'] = occupation;
    if (notes != null) data['notes'] = notes;

    await FirebaseFirestore.instance.collection('users').doc(uid).collection('documents').doc('trc').set(
          data,
          SetOptions(merge: true),
        );
  }

  Future<void> deleteStorageAtPath(String? path) async {
    if (path == null || path.isEmpty) return;
    if (!_canUseCloud) return;
    try {
      await FirebaseStorage.instance.ref(path).delete();
    } catch (e) {
      debugPrint('DocumentsService deleteStorage: $e');
    }
  }

  /// `users/{uid}/documents/passport` — সম্পাদনা ও প্রিফিলের জন্য।
  Future<Map<String, dynamic>?> fetchPassportDocumentMap() async {
    if (!_canUseCloud) return null;
    final uid = _uid;
    if (uid == null) return null;
    final snap = await FirebaseFirestore.instance.collection('users').doc(uid).collection('documents').doc('passport').get();
    if (!snap.exists) return null;
    return snap.data();
  }

  Future<void> deletePassportDocument({String? storagePath}) async {
    if (!_canUseCloud) return;
    final uid = _uid;
    if (uid == null) return;
    try {
      if (storagePath != null && storagePath.isNotEmpty) {
        await FirebaseStorage.instance.ref(storagePath).delete();
      }
    } catch (e) {
      debugPrint('DocumentsService deletePassport storage: $e');
    }
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).collection('documents').doc('passport').delete();
    } catch (e) {
      debugPrint('DocumentsService deletePassport firestore: $e');
    }
  }

  Future<void> deleteTrcDocument({String? storagePath}) async {
    if (!_canUseCloud) return;
    final uid = _uid;
    if (uid == null) return;
    try {
      if (storagePath != null && storagePath.isNotEmpty) {
        await FirebaseStorage.instance.ref(storagePath).delete();
      }
    } catch (e) {
      debugPrint('DocumentsService deleteTrc storage: $e');
    }
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).collection('documents').doc('trc').delete();
    } catch (e) {
      debugPrint('DocumentsService deleteTrc firestore: $e');
    }
  }

  /// `users/{uid}/documents/trc`
  Future<Map<String, dynamic>?> fetchTrcDocumentMap() async {
    if (!_canUseCloud) return null;
    final uid = _uid;
    if (uid == null) return null;
    final snap = await FirebaseFirestore.instance.collection('users').doc(uid).collection('documents').doc('trc').get();
    if (!snap.exists) return null;
    return snap.data();
  }

  // TODO(orphan-cleanup): ক্লাউড ফাংশন দিয়ে মেয়াদোত্তীর্ণ বা অ-রেফারেন্সড Storage অবজেক্ট পরিষ্কার করা যায়।
}
