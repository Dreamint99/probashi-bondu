import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:probashi_bondu/services/gemini/gemini_service.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/gemini_error_messages_bn.dart';

class ContractAnalyzerScreen extends StatefulWidget {
  const ContractAnalyzerScreen({super.key});

  @override
  State<ContractAnalyzerScreen> createState() => _ContractAnalyzerScreenState();
}

class _ContractAnalyzerScreenState extends State<ContractAnalyzerScreen> {
  String? _pickedName;
  Uint8List? _pickedBytes;
  String? _pickedMime;
  bool _busy = false;

  static String? _mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    return null;
  }

  Future<void> _pick() async {
    final r = await FilePicker.platform.pickFiles(withData: true);
    if (r == null || r.files.isEmpty) return;
    final f = r.files.single;
    final b = f.bytes;
    setState(() {
      _pickedName = f.name;
      _pickedBytes = b;
      _pickedMime = _mimeFromName(f.name);
    });
    if (b == null || b.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ফাইলের ডেটা পড়া যায়নি। ছোট ফাইল বেছে নিন বা আবার চেষ্টা করুন।')),
        );
      }
    }
  }

  Future<void> _analyze() async {
    final bytes = _pickedBytes;
    final mime = _pickedMime ?? 'application/octet-stream';
    if (bytes == null || bytes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('আগে একটি নথির ফাইল বা ছবি বেছে নিন।')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final data = await GeminiService.analyzeContractDocument(bytes: bytes, mimeType: mime);
      if (!mounted) return;
      await _showResultSheet(data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(geminiErrorMessageBn(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showResultSheet(Map<String, String> data) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          minChildSize: 0.45,
          maxChildSize: 0.94,
          builder: (_, scroll) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                children: [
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: PbColors.pastelGreen.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.fact_check_rounded, color: PbColors.iconGreen, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          data['title'] ?? 'চুক্তি সারাংশ',
                          style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                                color: PbColors.forest,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'ফাইল: ${_pickedName ?? '—'}',
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Theme.of(ctx).hintColor),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: PbColors.pastelOrange.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'এটি AI-জেনারেটেড ধারণা। সই বা গ্রহণের আগে আইনজীবী বা বিশ্বস্ত বিশেষজ্ঞের সাথে যাচাই করুন।',
                      style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: PbColors.forest, height: 1.4, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ResultBlock(icon: Icons.summarize_rounded, title: 'সংক্ষিপ্ত বিবরণ', body: data['summary'] ?? '—'),
                  _ResultBlock(icon: Icons.payments_rounded, title: 'বেতন / ভাতা', body: data['salary'] ?? '—'),
                  _ResultBlock(icon: Icons.work_outline_rounded, title: 'পদ / কাজ', body: data['role'] ?? '—'),
                  _ResultBlock(icon: Icons.calendar_month_rounded, title: 'মেয়াদ', body: data['duration'] ?? '—'),
                  _ResultBlock(icon: Icons.hotel_class_outlined, title: 'থাকার ব্যবস্থা', body: data['accommodation'] ?? '—'),
                  _ResultBlock(icon: Icons.schedule_rounded, title: 'ওভারটাইম', body: data['overtime'] ?? '—'),
                  _ResultBlock(
                    icon: Icons.warning_amber_rounded,
                    title: 'সন্দেহজনক / সতর্কতা',
                    body: data['warnings'] ?? '—',
                    accent: PbColors.pastelOrange,
                  ),
                  _ResultBlock(
                    icon: Icons.help_outline_rounded,
                    title: 'অনুপস্থিত / অস্পষ্ট তথ্য',
                    body: data['missing'] ?? '—',
                    accent: PbColors.pastelTeal,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('বন্ধ করুন', style: TextStyle(fontWeight: FontWeight.w800)),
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
    final t = Theme.of(context).textTheme;
    final hasFile = _pickedBytes != null && _pickedBytes!.isNotEmpty;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('কন্ট্রাক্ট অ্যানালাইজার'),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PbColors.pastelBlue.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PbColors.pastelBlue),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: PbColors.iconBlue, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'চুক্তি বা অফার লেটারের নথি বা ছবি আপলোড করুন। সারাংশ ও ঝুঁকি বাংলায় দেখানো হবে — চূড়ান্ত সিদ্ধান্তের আগে আইনজীবীর পরামর্শ নিন।',
                      style: t.bodySmall?.copyWith(color: PbColors.forest, height: 1.45, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: PbColors.cardStroke),
                ),
                elevation: 0,
                shadowColor: Colors.transparent,
                child: InkWell(
                  onTap: _busy ? null : _pick,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: PbColors.forest.withValues(alpha: 0.06),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            hasFile ? Icons.description_rounded : Icons.cloud_upload_rounded,
                            size: 48,
                            color: PbColors.forest.withValues(alpha: 0.65),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          hasFile ? (_pickedName ?? 'ফাইল নির্বাচিত') : 'ফাইল বেছে নিন',
                          textAlign: TextAlign.center,
                          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          hasFile ? 'আবার চাপলে অন্য ফাইল বদলাতে পারবেন' : 'নথি বা ছবি — সাধারণ ফরম্যাট',
                          textAlign: TextAlign.center,
                          style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
                        ),
                        if (hasFile) ...[
                          const SizedBox(height: 16),
                          TextButton.icon(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                      _pickedName = null;
                                      _pickedBytes = null;
                                      _pickedMime = null;
                                    }),
                            icon: const Icon(Icons.close_rounded),
                            label: const Text('ফাইল সরান'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: (_busy || !hasFile) ? null : _analyze,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(_busy ? 'বিশ্লেষণ চলছে…' : 'বিশ্লেষণ শুরু করুন'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultBlock extends StatelessWidget {
  const _ResultBlock({
    required this.icon,
    required this.title,
    required this.body,
    this.accent,
  });
  final IconData icon;
  final String title;
  final String body;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final bg = accent ?? PbColors.pastelBlue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: bg),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: PbColors.forest),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
