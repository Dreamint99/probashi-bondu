import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/models/ai_chat_message.dart';
import 'package:probashi_bondu/services/ai_chat_repository.dart';
import 'package:probashi_bondu/services/gemini/gemini_prompts.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/gemini_error_messages_bn.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _scroll = ScrollController();
  final _input = TextEditingController();
  Uint8List? _pickedBytes;
  String? _pickedMime;
  bool _bootstrapped = false;

  @override
  void dispose() {
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _bootstrap(AiChatRepository repo) async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    await repo.ensureTodayChat();
    if (mounted) _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _pickImage() async {
    final r = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (r == null || r.files.isEmpty) return;
    final f = r.files.single;
    final b = f.bytes;
    if (b == null || b.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ছবির ডেটা পড়া যায়নি। আবার চেষ্টা করুন।')),
        );
      }
      return;
    }
    setState(() {
      _pickedBytes = b;
      _pickedMime = _mimeFromName(f.name) ?? 'image/jpeg';
    });
  }

  static String? _mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    return null;
  }

  void _showHistorySheet(BuildContext context, AiChatRepository repo) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.92,
          builder: (_, sc) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: PbColors.cardStroke,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Text(
                      'চ্যাট ইতিহাস',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: PbColors.forest,
                          ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: sc,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      itemCount: repo.sessions.length,
                      itemBuilder: (c, i) {
                        final s = repo.sessions[i];
                        final df = DateFormat('d MMM, y');
                        final isToday = s.dayKey == AiChatRepository.todayDayKey();
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isToday ? PbColors.pastelTeal : PbColors.pastelBlue,
                            child: Icon(
                              isToday ? Icons.today_rounded : Icons.chat_bubble_outline_rounded,
                              color: PbColors.forest,
                            ),
                          ),
                          title: Text(s.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            isToday ? 'আজকের চ্যাট · ${df.format(s.updatedAt)}' : df.format(s.updatedAt),
                            style: TextStyle(color: Theme.of(ctx).hintColor, fontSize: 12),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: ctx,
                                builder: (x) => AlertDialog(
                                  title: const Text('চ্যাট মুছবেন?'),
                                  content: const Text('এই চ্যাটের সব বার্তা মুছে যাবে।'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(x, false), child: const Text('না')),
                                    FilledButton(onPressed: () => Navigator.pop(x, true), child: const Text('হ্যাঁ')),
                                  ],
                                ),
                              );
                              if (ok == true && ctx.mounted) {
                                await repo.deleteChat(s.id);
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (context.mounted) setState(() {});
                              }
                            },
                          ),
                          onTap: () async {
                            await repo.openChat(s.id);
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (context.mounted) {
                              setState(_scrollToBottom);
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        backgroundColor: PbColors.pageBackground,
        appBar: AppBar(title: const Text('প্রবাসী সহায়ক')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'চ্যাট সংরক্ষণের জন্য লগইন করুন।',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: PbColors.forestMuted),
            ),
          ),
        ),
      );
    }

    return Consumer2<AiChatRepository, UserProfileStore>(
      builder: (context, repo, profileStore, _) {
        if (!_bootstrapped) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap(repo));
        }

        if (repo.isLoading && repo.sessions.isEmpty) {
          return Scaffold(
            backgroundColor: PbColors.pageBackground,
            appBar: AppBar(title: const Text('প্রবাসী সহায়ক')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final errBn = repo.lastFailure != null ? geminiErrorMessageBn(repo.lastFailure!) : null;

        return Scaffold(
          backgroundColor: PbColors.pageBackground,
          appBar: AppBar(
            title: const Text('প্রবাসী সহায়ক'),
            centerTitle: false,
            actions: [
              IconButton(
                tooltip: 'আজকের চ্যাট',
                icon: const Icon(Icons.today_rounded),
                onPressed: repo.isSending
                    ? null
                    : () async {
                        await repo.openTodayChat();
                        setState(_scrollToBottom);
                      },
              ),
              IconButton(
                tooltip: 'নতুন চ্যাট',
                icon: const Icon(Icons.add_comment_rounded),
                onPressed: repo.isSending
                    ? null
                    : () async {
                        await repo.startNewChat();
                        setState(_scrollToBottom);
                      },
              ),
              IconButton(
                tooltip: 'ইতিহাস',
                icon: const Icon(Icons.history_rounded),
                onPressed: () => _showHistorySheet(context, repo),
              ),
              PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'clear') {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (x) => AlertDialog(
                        title: const Text('বার্তা মুছবেন?'),
                        content: const Text('এই চ্যাটের বার্তাগুলো মুছে ফেলা হবে; চ্যাটটি থাকবে।'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(x, false), child: const Text('না')),
                          FilledButton(onPressed: () => Navigator.pop(x, true), child: const Text('মুছুন')),
                        ],
                      ),
                    );
                    if (ok == true) await repo.deleteMessagesInActiveChat();
                    setState(_scrollToBottom);
                  }
                },
                itemBuilder: (c) => [
                  const PopupMenuItem(value: 'clear', child: Text('চ্যাট মুছুন (বার্তা)')),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              if (errBn != null)
                Material(
                  color: PbColors.pastelOrange.withValues(alpha: 0.35),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: PbColors.forest),
                        const SizedBox(width: 10),
                        Expanded(child: Text(errBn, style: const TextStyle(height: 1.35))),
                        TextButton(
                          onPressed: () {
                            repo.clearFailure();
                            setState(() {});
                          },
                          child: const Text('ঠিক আছে'),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: repo.messages.isEmpty && !repo.isSending
                    ? _WelcomeCard(onSuggestion: (s) {
                        _input.text = s;
                        setState(() {});
                      })
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: repo.messages.length + (repo.isSending ? 1 : 0),
                        itemBuilder: (c, i) {
                          if (repo.isSending && i == repo.messages.length) {
                            return const _TypingBubble();
                          }
                          final m = repo.messages[i];
                          return _MessageBubble(message: m);
                        },
                      ),
              ),
              if (_pickedBytes != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Image.memory(_pickedBytes!, height: 100, fit: BoxFit.cover, width: double.infinity),
                        IconButton.filled(
                          onPressed: () => setState(() {
                            _pickedBytes = null;
                            _pickedMime = null;
                          }),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              _InputBar(
                controller: _input,
                busy: repo.isSending,
                onAttach: _pickImage,
                onSend: () async {
                  final text = _input.text;
                  final bytes = _pickedBytes;
                  final mime = _pickedMime;
                  final ctx = GeminiPrompts.buildProfileContext(profileStore.savedProfile);
                  _input.clear();
                  setState(() {
                    _pickedBytes = null;
                    _pickedMime = null;
                  });
                  await repo.sendUserMessage(
                    text: text,
                    profileContext: ctx,
                    imageBytes: bytes,
                    imageMime: mime,
                  );
                  if (mounted) _scrollToBottom();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onSuggestion});
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                PbColors.forest.withValues(alpha: 0.08),
                PbColors.pastelTeal.withValues(alpha: 0.45),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: PbColors.forest.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: PbColors.iconTeal, size: 28),
                  const SizedBox(width: 10),
                  Text(
                    'আপনার প্রবাসী সহায়ক',
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'চাকরি, নথি, রেমিটেন্স বা দৈনন্দিন টিপস—বাংলায় জিজ্ঞাসা করুন। ছবি দিয়ে কাগজ বা সাইনবোর্ড বুঝতে চাইলে সংযুক্ত করুন।',
                style: t.bodyMedium?.copyWith(color: PbColors.forestMuted, height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'দ্রুত শুরু — একটি চাপ দিলেই প্রশ্ন ভরবে',
          style: t.labelLarge?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SugChip(
              label: 'ভিসা/পারমিট',
              onTap: () => onSuggestion('আমার কাজের পারমিট নিয়ে সাধারণ সতর্কতা কী কী?'),
            ),
            _SugChip(
              label: 'রেমিটেন্স টিপস',
              onTap: () => onSuggestion('রেমিটেন্স পাঠাতে খরচ কমানোর নিরাপদ উপায় বলুন।'),
            ),
            _SugChip(
              label: 'পাসপোর্ট',
              onTap: () => onSuggestion('পাসপোর্ট নবায়নের ধাপ সংক্ষেপে বলুন।'),
            ),
            _SugChip(
              label: 'সৌদি/ইউএই',
              onTap: () => onSuggestion('গাল্ফে নতুন প্রবাসী হিসেবে প্রথম সপ্তাহে কী মনে রাখব?'),
            ),
            _SugChip(
              label: 'চুক্তি',
              onTap: () => onSuggestion('চাকরির চুক্তিতে কী কী দেখে নেওয়া উচিত?'),
            ),
            _SugChip(
              label: 'স্বাস্থ্য',
              onTap: () => onSuggestion('প্রবাসে সাধারণ স্বাস্থ্য সুরক্ষার পরামর্শ দিন।'),
            ),
          ],
        ),
      ],
    );
  }
}

class _SugChip extends StatelessWidget {
  const _SugChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      onPressed: onTap,
      backgroundColor: Colors.white,
      side: BorderSide(color: PbColors.forest.withValues(alpha: 0.15)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final AiChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AiMessageRole.user;
    final align = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final bg = isUser ? PbColors.forest : Colors.white;
    final fg = isUser ? PbColors.onForest : PbColors.forest;
    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.86),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
            border: isUser ? null : Border.all(color: PbColors.cardStroke),
            boxShadow: isUser
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.imageUrl != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      message.imageUrl!,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              SelectableText(
                message.text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg, height: 1.42),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: PbColors.cardStroke),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: PbColors.forest.withValues(alpha: 0.5)),
            ),
            const SizedBox(width: 12),
            Text(
              'উত্তর তৈরি হচ্ছে…',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: PbColors.forestMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.busy,
    required this.onSend,
    required this.onAttach,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;
  final VoidCallback onAttach;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: PbColors.forest.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: PbColors.forest.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                IconButton.filledTonal(
                  style: IconButton.styleFrom(
                    backgroundColor: PbColors.pastelTeal.withValues(alpha: 0.55),
                  ),
                  onPressed: busy ? null : onAttach,
                  icon: Icon(Icons.add_photo_alternate_outlined, color: PbColors.forest.withValues(alpha: 0.85)),
                  tooltip: 'ছবি সংযুক্ত',
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => busy ? null : onSend(),
                    decoration: InputDecoration(
                      hintText: 'বাংলায় লিখুন…',
                      hintStyle: TextStyle(color: Theme.of(context).hintColor.withValues(alpha: 0.85)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                ),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: PbColors.forest,
                    foregroundColor: PbColors.onForest,
                    padding: const EdgeInsets.all(14),
                  ),
                  onPressed: busy ? null : onSend,
                  icon: busy
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
