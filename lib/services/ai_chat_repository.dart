import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:probashi_bondu/config/app_secrets.dart';
import 'package:probashi_bondu/models/ai_chat_message.dart';
import 'package:probashi_bondu/models/ai_chat_session.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';
import 'package:probashi_bondu/services/gemini/gemini_service.dart';
import 'package:uuid/uuid.dart';

/// AI চ্যাট সেশন + বার্তা (Firestore) + Gemini।
class AiChatRepository extends ChangeNotifier {
  AiChatRepository() {
    try {
      if (Firebase.apps.isNotEmpty) {
        FirebaseAuth.instance.authStateChanges().listen((_) {
          Future.microtask(_onAuthChanged);
        });
      }
    } catch (_) {}
    Future.microtask(_bootstrap);
  }

  static final _uuid = Uuid();

  final List<AiChatSession> _sessions = [];
  String? _activeChatId;
  final List<AiChatMessage> _messages = [];

  bool _loading = false;
  bool _sending = false;
  Object? _lastFailure;

  List<AiChatSession> get sessions => List.unmodifiable(_sessions);
  String? get activeChatId => _activeChatId;
  List<AiChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _loading;
  bool get isSending => _sending;
  Object? get lastFailure => _lastFailure;

  void clearFailure() {
    _lastFailure = null;
    notifyListeners();
  }

  static String todayDayKey() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  String? _uid() {
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>>? _chatsCol() {
    final uid = _uid();
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('ai_chats');
  }

  Future<void> _bootstrap() async {
    await _onAuthChanged();
  }

  Future<void> _onAuthChanged() async {
    _sessions.clear();
    _messages.clear();
    _activeChatId = null;
    _lastFailure = null;
    final uid = _uid();
    if (uid == null || !FirebaseBootstrap.instance.isReady) {
      notifyListeners();
      return;
    }
    await loadSessions();
    notifyListeners();
  }

  Future<void> loadSessions() async {
    final col = _chatsCol();
    if (col == null) return;
    _loading = true;
    _lastFailure = null;
    notifyListeners();
    try {
      final snap = await col.get();
      _sessions
        ..clear()
        ..addAll(snap.docs.map(AiChatSession.fromDoc))
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e, st) {
      debugPrint('AiChatRepository loadSessions: $e\n$st');
      _lastFailure = 'চ্যাট তালিকা লোড ব্যর্থ। আবার চেষ্টা করুন।';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// হোম খুললে: আজকের সেশন না থাকলে তৈরি, থাকলে খুলুন।
  Future<void> ensureTodayChat() async {
    if (_uid() == null) return;
    await loadSessions();
    final today = todayDayKey();
    final todays = _sessions.where((s) => s.dayKey == today).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    if (todays.isNotEmpty) {
      await openChat(todays.first.id);
      return;
    }
    await startNewChat(title: 'আজকের চ্যাট', dayKey: today);
  }

  Future<void> openChat(String chatId) async {
    _activeChatId = chatId;
    await _loadMessages();
    notifyListeners();
  }

  Future<void> _loadMessages() async {
    final id = _activeChatId;
    final col = _chatsCol();
    if (id == null || col == null) return;
    try {
      final snap = await col.doc(id).collection('messages').orderBy('createdAt').get();
      _messages
        ..clear()
        ..addAll(snap.docs.map(AiChatMessage.fromDoc));
    } catch (e, st) {
      debugPrint('AiChatRepository _loadMessages: $e\n$st');
      _lastFailure = 'বার্তা লোড ব্যর্থ।';
    }
    notifyListeners();
  }

  Future<void> startNewChat({String title = 'নতুন চ্যাট', String? dayKey}) async {
    final col = _chatsCol();
    if (col == null) {
      _lastFailure = 'লগইন প্রয়োজন।';
      notifyListeners();
      return;
    }
    final id = _uuid.v4();
    final now = DateTime.now();
    final session = AiChatSession(
      id: id,
      dayKey: dayKey ?? todayDayKey(),
      title: title,
      createdAt: now,
      updatedAt: now,
    );
    try {
      await col.doc(id).set(session.toWriteMap());
      await loadSessions();
      await openChat(id);
    } catch (e, st) {
      debugPrint('startNewChat: $e\n$st');
      _lastFailure = 'নতুন চ্যাট তৈরি ব্যর্থ।';
      notifyListeners();
    }
  }

  Future<void> openTodayChat() async {
    await ensureTodayChat();
  }

  Future<void> deleteMessagesInActiveChat() async {
    final id = _activeChatId;
    final col = _chatsCol();
    if (id == null || col == null) return;
    final msgCol = col.doc(id).collection('messages');
    try {
      await _deleteQueryBatch(msgCol);
      await col.doc(id).update({
        'title': 'চ্যাট',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _messages.clear();
      await loadSessions();
      if (_activeChatId == id) await openChat(id);
    } catch (e, st) {
      debugPrint('deleteMessagesInActiveChat: $e\n$st');
      _lastFailure = 'চ্যাট মুছতে ব্যর্থ।';
      notifyListeners();
    }
  }

  Future<void> deleteChat(String chatId) async {
    final col = _chatsCol();
    if (col == null) return;
    try {
      await _deleteQueryBatch(col.doc(chatId).collection('messages'));
      await col.doc(chatId).delete();
      if (_activeChatId == chatId) {
        _activeChatId = null;
        _messages.clear();
      }
      await loadSessions();
    } catch (e, st) {
      debugPrint('deleteChat: $e\n$st');
      _lastFailure = 'চ্যাট মুছতে ব্যর্থ।';
      notifyListeners();
    }
  }

  static Future<void> _deleteQueryBatch(CollectionReference<Map<String, dynamic>> ref) async {
    while (true) {
      final snap = await ref.limit(400).get();
      if (snap.docs.isEmpty) break;
      final batch = FirebaseFirestore.instance.batch();
      for (final d in snap.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }

  Future<void> sendUserMessage({
    required String text,
    required String profileContext,
    Uint8List? imageBytes,
    String? imageMime,
  }) async {
    _lastFailure = null;
    final uid = _uid();
    final col = _chatsCol();
    if (uid == null || col == null) {
      _lastFailure = 'চ্যাট সংরক্ষণের জন্য লগইন করুন।';
      notifyListeners();
      return;
    }
    if (!AppSecrets.hasGeminiApiKey) {
      _lastFailure = GeminiMissingKeyException();
      notifyListeners();
      return;
    }

    final trimmed = text.trim();
    if (trimmed.isEmpty && (imageBytes == null || imageBytes.isEmpty)) {
      _lastFailure = 'কিছু লিখুন বা ছবি যোগ করুন।';
      notifyListeners();
      return;
    }

    if (_activeChatId == null) {
      await ensureTodayChat();
    }
    final chatId = _activeChatId;
    if (chatId == null) {
      _lastFailure = 'সক্রিয় চ্যাট নেই।';
      notifyListeners();
      return;
    }

    if (imageBytes != null && imageBytes.isNotEmpty) {
      try {
        GeminiService.assertImageSize(imageBytes);
      } catch (e) {
        _lastFailure = e;
        notifyListeners();
        return;
      }
    }

    final userMsgId = _uuid.v4();
    String? imageUrl;
    String? storedMime = imageMime;
    if (imageBytes != null && imageBytes.isNotEmpty) {
      try {
        imageUrl = await _uploadImage(uid, chatId, userMsgId, imageBytes, imageMime ?? 'image/jpeg');
        storedMime = imageMime ?? 'image/jpeg';
      } catch (e, st) {
        debugPrint('upload: $e\n$st');
        _lastFailure = 'ছবি আপলোড ব্যর্থ। আবার চেষ্টা করুন।';
        notifyListeners();
        return;
      }
    }

    final displayText = trimmed.isEmpty && imageBytes != null && imageBytes.isNotEmpty
        ? 'ছবি পাঠানো হয়েছে।'
        : trimmed;

    final userMsg = AiChatMessage(
      id: userMsgId,
      role: AiMessageRole.user,
      text: displayText,
      imageUrl: imageUrl,
      imageMime: storedMime,
      createdAt: DateTime.now(),
    );

    try {
      await col.doc(chatId).collection('messages').doc(userMsgId).set(userMsg.toWriteMap());
      await _maybeSetTitleFromFirstMessage(chatId, displayText);
      await col.doc(chatId).update({'updatedAt': FieldValue.serverTimestamp()});
      await _loadMessages();
    } catch (e, st) {
      debugPrint('save user msg: $e\n$st');
      _lastFailure = 'বার্তা সংরক্ষণ ব্যর্থ।';
      notifyListeners();
      return;
    }

    _sending = true;
    notifyListeners();

    try {
      final prior = _messages.length > 1 ? _messages.sublist(0, _messages.length - 1) : <AiChatMessage>[];
      final turns = prior.map(_toTurn).toList();
      final history = GeminiService.historyFromTurns(turns);

      final promptText = trimmed.isEmpty && imageBytes != null && imageBytes.isNotEmpty
          ? 'এই ছবিটি দেখুন। বাংলায় বুঝিয়ে দিন—কী আছে, কী লেখা আছে (যদি থাকে), এবং এটি গুরুত্বপূর্ণ কি না।'
          : trimmed;

      final reply = await GeminiService.chatReply(
        history: history,
        userText: promptText,
        imageBytes: imageBytes,
        imageMime: imageMime,
        profileContext: profileContext,
      );

      final modelId = _uuid.v4();
      final modelMsg = AiChatMessage(
        id: modelId,
        role: AiMessageRole.model,
        text: reply,
        createdAt: DateTime.now(),
      );
      await col.doc(chatId).collection('messages').doc(modelId).set(modelMsg.toWriteMap());
      await col.doc(chatId).update({'updatedAt': FieldValue.serverTimestamp()});
      await loadSessions();
      await _loadMessages();
    } catch (e, st) {
      debugPrint('Gemini chat: $e\n$st');
      _lastFailure = e;
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  ({String role, String text}) _toTurn(AiChatMessage m) {
    final role = m.role == AiMessageRole.model ? 'model' : 'user';
    var t = m.text;
    if (m.imageUrl != null && t.isEmpty) {
      t = '(ছবি পাঠানো হয়েছিল)';
    } else if (m.imageUrl != null && t == 'ছবি পাঠানো হয়েছে।') {
      t = '$t (ছবি সংযুক্ত)';
    }
    return (role: role, text: t);
  }

  Future<void> _maybeSetTitleFromFirstMessage(String chatId, String text) async {
    final col = _chatsCol();
    if (col == null) return;
    final doc = await col.doc(chatId).get();
    final data = doc.data();
    final title = data?['title'] as String? ?? '';
    // 'আজকের চ্যাট' শিরোনাম ধরে রাখি; শুধু জেনেরিক নতুন চ্যাটে প্রিভিউ টাইটেল।
    if (title != 'নতুন চ্যাট' && title != 'চ্যাট') return;
    final short = text.length > 42 ? '${text.substring(0, 42)}…' : text;
    if (short.trim().isEmpty) return;
    await col.doc(chatId).update({'title': short});
  }

  Future<String> _uploadImage(
    String uid,
    String chatId,
    String messageId,
    Uint8List bytes,
    String mime,
  ) async {
    final lower = mime.toLowerCase();
    final ext = lower.contains('png')
        ? 'png'
        : lower.contains('webp')
            ? 'webp'
            : lower.contains('gif')
                ? 'gif'
                : 'jpg';
    final path = 'users/$uid/ai_chat_uploads/$chatId/${messageId}_chat.$ext';
    final ref = FirebaseStorage.instance.ref(path);
    await ref.putData(bytes, SettableMetadata(contentType: mime));
    return ref.getDownloadURL();
  }
}
