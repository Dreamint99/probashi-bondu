import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:probashi_bondu/data/vault_document_categories.dart';
import 'package:probashi_bondu/models/vault_item.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ভল্ট: লোকাল তালিকা + (সম্ভব হলে) Storage + Firestore মেটাডেটা।
class VaultRepository extends ChangeNotifier {
  VaultRepository() {
    try {
      if (Firebase.apps.isNotEmpty) {
        FirebaseAuth.instance.authStateChanges().listen((_) {
          Future.microtask(reloadForUserChange);
        });
      }
    } catch (_) {}
    Future.microtask(_bootstrap);
  }

  static String? _uid() {
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  static String _prefsKey() => 'pb_vault_items_v1_${_uid() ?? 'guest'}';

  final List<VaultItem> _items = [];
  List<VaultItem> get items => List.unmodifiable(_items);

  bool _uploading = false;
  double _uploadProgress = 0;
  bool get isUploading => _uploading;
  double get uploadProgress => _uploadProgress;

  Future<void> _bootstrap() async {
    await _loadLocal();
    await refreshFromCloudIfPossible();
    notifyListeners();
  }

  Future<void> reloadForUserChange() async {
    _items.clear();
    await _loadLocal();
    await refreshFromCloudIfPossible();
    notifyListeners();
  }

  Future<void> _loadLocal() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_prefsKey());
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _items
        ..clear()
        ..addAll(list.map((e) => VaultItem.fromJson(Map<String, dynamic>.from(e as Map))));
      _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {}
  }

  Future<void> _saveLocal() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_prefsKey(), jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  void _upsertFromCloud(VaultItem v) {
    final idx = _items.indexWhere((x) => x.id == v.id);
    if (idx < 0) {
      _items.add(v);
      return;
    }
    final local = _items[idx];
    final cloudT = v.updatedAt ?? v.createdAt;
    final localT = local.updatedAt ?? local.createdAt;
    _items[idx] = cloudT.isAfter(localT) ? v : local;
  }

  Future<void> refreshFromCloudIfPossible() async {
    if (!FirebaseBootstrap.instance.isReady || Firebase.apps.isEmpty) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).collection('vault_items').get();
      for (final d in snap.docs) {
        final m = d.data();
        m['id'] = d.id;
        final v = VaultItem.fromJson(Map<String, dynamic>.from(m));
        _upsertFromCloud(v);
      }
      _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      await _saveLocal();
      notifyListeners();
    } catch (e) {
      debugPrint('VaultRepository cloud: $e');
    }
  }

  /// লেগাসি: `documentType` বাংলা চিপ থেকে আসতে পারে। নতুন কোড `categoryKey` পাঠায়।
  Future<String?> pickAndAddVaultFile({String? documentType, String? categoryKey}) async {
    final r = await FilePicker.platform.pickFiles(withData: kIsWeb);
    if (r == null || r.files.isEmpty) return null;
    final f = r.files.single;
    final bytes = f.bytes;
    if (bytes == null || bytes.isEmpty) return 'ফাইল পড়া যায়নি।';
    return addVaultDocument(
      bytes: bytes,
      fileName: f.name,
      extension: f.extension,
      categoryKey: categoryKey ?? kVaultCatOther,
      legacyDocumentTypeLabel: documentType,
    );
  }

  Future<String?> addVaultDocument({
    required Uint8List bytes,
    required String fileName,
    String? extension,
    String categoryKey = kVaultCatOther,
    String? notes,
    String? labelOverride,
    Uint8List? backBytes,
    String? backFileName,
    String? backExtension,
    String? legacyDocumentTypeLabel,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final name = labelOverride?.trim().isNotEmpty == true ? labelOverride!.trim() : fileName;
    final size = bytes.length;

    String? url;
    String? path;
    String? backUrl;
    String? backPath;
    final now = DateTime.now();

    if (FirebaseBootstrap.instance.isReady && Firebase.apps.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null && bytes.isNotEmpty) {
        try {
          _uploading = true;
          _uploadProgress = 0;
          notifyListeners();

          Future<void> uploadOne(Uint8List data, String fname, int step, int total) async {
            final safe = fname.replaceAll(RegExp(r'[/\\]'), '_');
            final pth = 'users/$uid/vault/${id}_${step}_$safe';
            final ref = FirebaseStorage.instance.ref(pth);
            final ext = fname.contains('.') ? fname.split('.').last : (extension ?? 'bin');
            final meta = SettableMetadata(contentType: _mimeFromExt(ext));
            final task = ref.putData(data, meta);
            task.snapshotEvents.listen((s) {
              final t = s.totalBytes;
              if (t > 0) {
                final frac = s.bytesTransferred / t;
                _uploadProgress = (step - 1 + frac) / total;
                notifyListeners();
              }
            });
            await task;
            if (step == 1) {
              path = pth;
              url = await ref.getDownloadURL();
            } else {
              backPath = pth;
              backUrl = await ref.getDownloadURL();
            }
          }

          final totalSteps = backBytes != null && backBytes.isNotEmpty ? 2 : 1;
          await uploadOne(bytes, fileName, 1, totalSteps);
          if (backBytes != null && backBytes.isNotEmpty) {
            final bf = (backFileName?.trim().isNotEmpty == true) ? backFileName! : 'back_$fileName';
            await uploadOne(backBytes, bf, 2, totalSteps);
          }

          await FirebaseFirestore.instance.collection('users').doc(uid).collection('vault_items').doc(id).set({
            'id': id,
            'label': name,
            'createdAt': now.toIso8601String(),
            'updatedAt': now.toIso8601String(),
            'storageUrl': url,
            'storagePath': path,
            'mimeType': extension,
            'bytesHint': size,
            'documentType': legacyDocumentTypeLabel,
            'categoryKey': categoryKey,
            'notes': notes,
            if (backUrl != null) 'backStorageUrl': backUrl,
            if (backPath != null) 'backStoragePath': backPath,
            if (backExtension != null) 'backMimeType': backExtension,
            if (backFileName != null) 'backFileName': backFileName,
            if (backBytes != null) 'backBytesHint': backBytes.length,
          });
        } catch (e) {
          debugPrint('VaultRepository upload: $e');
          _uploading = false;
          _uploadProgress = 0;
          notifyListeners();
          return 'আপলোড সম্ভব হয়নি। ফায়ারবেস সেটআপ বা নিয়ম চেক করুন।';
        }
        _uploading = false;
        _uploadProgress = 0;
        notifyListeners();
      }
    }

    _items.insert(
      0,
      VaultItem(
        id: id,
        label: name,
        createdAt: now,
        storageUrl: url,
        storagePath: path,
        mimeType: extension,
        bytesHint: size,
        documentType: legacyDocumentTypeLabel,
        categoryKey: categoryKey,
        notes: notes,
        backStorageUrl: backUrl,
        backStoragePath: backPath,
        backMimeType: backExtension,
        backFileName: backFileName,
        backBytesHint: backBytes?.length,
        updatedAt: now,
      ),
    );
    await _saveLocal();
    notifyListeners();
    return null;
  }

  Future<String?> updateVaultItem(VaultItem revised) async {
    final i = _items.indexWhere((e) => e.id == revised.id);
    if (i < 0) return 'খুঁজে পাওয়া যায়নি';

    final merged = revised.copyWith(updatedAt: DateTime.now());
    _items[i] = merged;
    await _saveLocal();

    if (FirebaseBootstrap.instance.isReady && Firebase.apps.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          await FirebaseFirestore.instance.collection('users').doc(uid).collection('vault_items').doc(merged.id).set({
            'id': merged.id,
            'label': merged.label,
            'createdAt': merged.createdAt.toIso8601String(),
            'updatedAt': merged.updatedAt!.toIso8601String(),
            'storageUrl': merged.storageUrl,
            'storagePath': merged.storagePath,
            'mimeType': merged.mimeType,
            'bytesHint': merged.bytesHint,
            if (merged.documentType != null) 'documentType': merged.documentType,
            'categoryKey': merged.categoryKey,
            'notes': merged.notes,
            'backStorageUrl': merged.backStorageUrl,
            'backStoragePath': merged.backStoragePath,
            'backMimeType': merged.backMimeType,
            'backFileName': merged.backFileName,
            'backBytesHint': merged.backBytesHint,
          }, SetOptions(merge: true));
        } catch (e) {
          debugPrint('VaultRepository update: $e');
          return 'ক্লাউড আপডেট ব্যর্থ।';
        }
      }
    }
    notifyListeners();
    return null;
  }

  Future<String?> attachBackToVaultItem(
    String id, {
    required Uint8List bytes,
    required String fileName,
    String? extension,
  }) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return 'খুঁজে পাওয়া যায়নি';
    final item = _items[i];

    String? backUrl;
    String? backPath;

    if (FirebaseBootstrap.instance.isReady && Firebase.apps.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null && bytes.isNotEmpty) {
        try {
          _uploading = true;
          _uploadProgress = 0;
          notifyListeners();
          final safe = fileName.replaceAll(RegExp(r'[/\\]'), '_');
          final pth = 'users/$uid/vault/${id}_back_${DateTime.now().millisecondsSinceEpoch}_$safe';
          final ref = FirebaseStorage.instance.ref(pth);
          final meta = SettableMetadata(contentType: extension != null ? _mimeFromExt(extension) : null);
          final uploadTask = ref.putData(bytes, meta);
          uploadTask.snapshotEvents.listen((s) {
            final tot = s.totalBytes;
            if (tot > 0) {
              _uploadProgress = s.bytesTransferred / tot;
              notifyListeners();
            }
          });
          await uploadTask;
          backPath = pth;
          backUrl = await ref.getDownloadURL();
        } catch (e) {
          debugPrint('VaultRepository back upload: $e');
          _uploading = false;
          _uploadProgress = 0;
          notifyListeners();
          return 'ব্যাক সাইড আপলোড ব্যর্থ।';
        }
        _uploading = false;
        _uploadProgress = 0;
        notifyListeners();
      }
    }

    final updated = item.copyWith(
      backStorageUrl: backUrl ?? item.backStorageUrl,
      backStoragePath: backPath ?? item.backStoragePath,
      backMimeType: extension ?? item.backMimeType,
      backFileName: fileName,
      backBytesHint: bytes.length,
      updatedAt: DateTime.now(),
    );
    _items[i] = updated;
    await _saveLocal();

    if (FirebaseBootstrap.instance.isReady && Firebase.apps.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          await FirebaseFirestore.instance.collection('users').doc(uid).collection('vault_items').doc(id).set({
            'backStorageUrl': updated.backStorageUrl,
            'backStoragePath': updated.backStoragePath,
            'backMimeType': updated.backMimeType,
            'backFileName': updated.backFileName,
            'backBytesHint': updated.backBytesHint,
            'updatedAt': updated.updatedAt!.toIso8601String(),
          }, SetOptions(merge: true));
        } catch (e) {
          debugPrint('VaultRepository back firestore: $e');
        }
      }
    }
    notifyListeners();
    return null;
  }

  bool hasSimilarVaultLabel(String label) {
    final t = label.trim().toLowerCase();
    if (t.isEmpty) return false;
    return _items.any((e) => e.label.trim().toLowerCase() == t);
  }

  Future<String?> removeItem(String id) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return 'খুঁজে পাওয়া যায়নি';
    final item = _items[i];

    if (FirebaseBootstrap.instance.isReady && Firebase.apps.isNotEmpty) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          if (item.storagePath != null && item.storagePath!.isNotEmpty) {
            await FirebaseStorage.instance.ref(item.storagePath!).delete();
          }
          if (item.backStoragePath != null && item.backStoragePath!.isNotEmpty) {
            try {
              await FirebaseStorage.instance.ref(item.backStoragePath!).delete();
            } catch (_) {}
          }
          await FirebaseFirestore.instance.collection('users').doc(uid).collection('vault_items').doc(id).delete();
        } catch (e) {
          debugPrint('VaultRepository remove: $e');
          return 'ক্লাউড থেকে মুছতে সমস্যা। আবার চেষ্টা করুন।';
        }
      }
    }

    _items.removeAt(i);
    await _saveLocal();
    notifyListeners();
    return null;
  }

  static String? _mimeFromExt(String ext) {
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
}
