import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:probashi_bondu/services/gemini/gemini_service.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/gemini_error_messages_bn.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  String _from = 'bn';
  String _to = 'en';
  final _input = TextEditingController();
  String _output = '';
  bool _busy = false;
  bool _hasTranslated = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  static String _langLabel(String code) {
    switch (code) {
      case 'bn':
        return 'বাংলা';
      case 'en':
        return 'ইংরেজি';
      case 'ar':
        return 'আরবি';
      default:
        return code;
    }
  }

  Future<void> _runTranslate() async {
    final input = _input.text.trim();
    if (input.isEmpty) {
      setState(() {
        _output = '';
        _hasTranslated = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('উপরের ঘরে লিখুন, তারপর «অনুবাদ করুন» চাপুন।')),
      );
      return;
    }
    if (_from == _to) {
      setState(() => _output = 'উৎস ও লক্ষ্য ভাষা আলাদা করুন।');
      return;
    }
    setState(() => _busy = true);
    try {
      final out = await GeminiService.translate(
        text: input,
        fromLabel: _langLabel(_from),
        toLabel: _langLabel(_to),
      );
      if (mounted) {
        setState(() {
          _output = out;
          _hasTranslated = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _output = geminiErrorMessageBn(e);
          _hasTranslated = true;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _swap() {
    setState(() {
      final t = _from;
      _from = _to;
      _to = t;
    });
  }

  void _applyPhrase(String text) {
    _input.text = text;
    setState(() {});
  }

  Future<void> _copyOutput() async {
    if (_output.isEmpty || !_hasTranslated) return;
    await Clipboard.setData(ClipboardData(text: _output));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('অনুবাদ কপি হয়েছে।')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(
        title: const Text('ট্রান্সলেটর'),
        actions: [
          if (_hasTranslated && _output.isNotEmpty)
            IconButton(
              tooltip: 'কপি',
              onPressed: _copyOutput,
              icon: const Icon(Icons.copy_rounded),
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 560;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PbColors.cardStroke),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _LangChip(label: 'বাংলা', selected: _from == 'bn', onTap: () => setState(() => _from = 'bn'))),
                      Expanded(child: _LangChip(label: 'ইংরেজি', selected: _from == 'en', onTap: () => setState(() => _from = 'en'))),
                      Expanded(child: _LangChip(label: 'আরবি', selected: _from == 'ar', onTap: () => setState(() => _from = 'ar'))),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text('থেকে', style: t.labelLarge?.copyWith(color: PbColors.forestMuted, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Material(
                      color: PbColors.forest.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      child: IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: PbColors.forest.withValues(alpha: 0.12),
                          foregroundColor: PbColors.forest,
                        ),
                        onPressed: _swap,
                        icon: const Icon(Icons.swap_horiz_rounded),
                        tooltip: 'ভাষা বদল',
                      ),
                    ),
                    const Spacer(),
                    Text('পর্যন্ত', style: t.labelLarge?.copyWith(color: PbColors.forestMuted, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PbColors.cardStroke),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _LangChip(label: 'বাংলা', selected: _to == 'bn', onTap: () => setState(() => _to = 'bn'))),
                      Expanded(child: _LangChip(label: 'ইংরেজি', selected: _to == 'en', onTap: () => setState(() => _to = 'en'))),
                      Expanded(child: _LangChip(label: 'আরবি', selected: _to == 'ar', onTap: () => setState(() => _to = 'ar'))),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('দ্রুত বাক্য', style: t.labelLarge?.copyWith(color: PbColors.forestMuted, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _PhraseChip(label: 'ধন্যবাদ', onTap: () => _applyPhrase('ধন্যবাদ')),
                          _PhraseChip(label: 'কোথায় হাসপাতাল?', onTap: () => _applyPhrase('কোথায় হাসপাতাল?')),
                          _PhraseChip(label: 'আমি বুঝিনি', onTap: () => _applyPhrase('আমি বুঝিনি')),
                          _PhraseChip(label: 'সাহায্য লাগবে', onTap: () => _applyPhrase('আমার সাহায্য দরকার')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _InputPane(controller: _input, t: t)),
                            const SizedBox(width: 14),
                            Expanded(child: _OutputPane(output: _output, hasTranslated: _hasTranslated, t: t)),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 5, child: _InputPane(controller: _input, t: t)),
                            const SizedBox(height: 12),
                            Expanded(flex: 5, child: _OutputPane(output: _output, hasTranslated: _hasTranslated, t: t)),
                          ],
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _runTranslate,
                        icon: _busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.translate_rounded),
                        label: Text(_busy ? 'অনুবাদ হচ্ছে…' : 'অনুবাদ করুন'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: _hasTranslated && _output.isNotEmpty ? _copyOutput : null,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Icon(Icons.copy_rounded),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PhraseChip extends StatelessWidget {
  const _PhraseChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label),
        onPressed: onTap,
        backgroundColor: Colors.white,
        side: BorderSide(color: PbColors.cardStroke),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _InputPane extends StatelessWidget {
  const _InputPane({required this.controller, required this.t});
  final TextEditingController controller;
  final TextTheme t;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PbColors.cardStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('উৎস', style: t.labelLarge?.copyWith(color: PbColors.forestMuted, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'যা বুঝতে বা বলতে চান, এখানে লিখুন…',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutputPane extends StatelessWidget {
  const _OutputPane({required this.output, required this.hasTranslated, required this.t});
  final String output;
  final bool hasTranslated;
  final TextTheme t;

  @override
  Widget build(BuildContext context) {
    final empty = !hasTranslated || output.isEmpty;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PbColors.forest.withValues(alpha: 0.07),
            PbColors.pastelTeal.withValues(alpha: 0.45),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PbColors.forest.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ফলাফল', style: t.labelLarge?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Expanded(
            child: empty
                ? Center(
                    child: Text(
                      'অনুবাদ এখানে দেখা যাবে।\nনিচের বোতামে চাপুন।',
                      textAlign: TextAlign.center,
                      style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.45),
                    ),
                  )
                : SingleChildScrollView(
                    child: SelectableText(
                      output,
                      style: t.bodyLarge?.copyWith(height: 1.5, color: PbColors.forest),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: selected ? PbColors.forest : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: selected ? PbColors.onForest : PbColors.forest,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
