import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/services/gemini/gemini_prompts.dart';
import 'package:probashi_bondu/services/gemini/gemini_service.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/bn_date_format.dart';
import 'package:probashi_bondu/utils/gemini_error_messages_bn.dart';

class CvMakerScreen extends StatefulWidget {
  const CvMakerScreen({super.key});

  @override
  State<CvMakerScreen> createState() => _CvMakerScreenState();
}

class _CvMakerScreenState extends State<CvMakerScreen> {
  final _summaryBn = TextEditingController();
  final _summaryEn = TextEditingController();
  final _skillsBn = TextEditingController();
  final _skillsEn = TextEditingController();
  final _objectiveBn = TextEditingController();
  final _objectiveEn = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _summaryBn.dispose();
    _summaryEn.dispose();
    _skillsBn.dispose();
    _skillsEn.dispose();
    _objectiveBn.dispose();
    _objectiveEn.dispose();
    super.dispose();
  }

  Future<void> _generateWithAi(UserProfileStore store) async {
    final p = store.savedProfile;
    final ctx =
        '${GeminiPrompts.buildProfileContext(p)}\n\nপ্রোফাইল JSON:\n${GeminiPrompts.profileJsonForCv(p)}';
    setState(() => _busy = true);
    try {
      final s = await GeminiService.generateCvSections(profileContext: ctx);
      if (!mounted) return;
      setState(() {
        _summaryBn.text = s.summaryBn;
        _summaryEn.text = s.summaryEn;
        _skillsBn.text = s.skillsBn;
        _skillsEn.text = s.skillsEn;
        _objectiveBn.text = s.objectiveBn;
        _objectiveEn.text = s.objectiveEn;
      });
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

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      appBar: AppBar(title: const Text('সিভি মেকার')),
      body: Consumer<UserProfileStore>(
        builder: (context, store, _) {
          final p = store.savedProfile;
          final name = p?.fullName.trim().isNotEmpty == true ? p!.fullName : 'নাম প্রোফাইলে যোগ করুন';
          final job = p?.jobTitle.trim().isNotEmpty == true ? p!.jobTitle : 'পদবি প্রোফাইলে যোগ করুন';
          final country = p?.currentCountry ?? 'দেশ নির্ধারণ করুন';
          final salary = p?.monthlySalary != null ? formatBnMoney(p!.monthlySalary) : '—';

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                'প্রোফাইল থেকে প্রিভিউ। স্মার্ট সহায়ক দিয়ে বাংলা ও ইংরেজি টেক্সট তৈরি করে নিচে সম্পাদনা করতে পারবেন।',
                style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy ? null : () => _generateWithAi(store),
                icon: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.auto_awesome_rounded),
                label: Text(_busy ? 'তৈরি হচ্ছে…' : 'স্মার্ট সহায়কে বিষয়বস্তু তৈরি করুন'),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: PbColors.cardStroke),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: PbColors.pastelGreen,
                          child: Icon(Icons.person_rounded, size: 32, color: PbColors.iconGreen),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: t.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                              ),
                              const SizedBox(height: 4),
                              Text(job, style: t.titleSmall?.copyWith(color: PbColors.forestMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(color: PbColors.cardStroke),
                    const SizedBox(height: 12),
                    _CvLine(icon: Icons.public_rounded, title: 'অবস্থান', value: country),
                    _CvLine(icon: Icons.payments_outlined, title: 'আনুমানিক আয়', value: salary),
                    if (p?.nationality != null)
                      _CvLine(icon: Icons.flag_outlined, title: 'জাতীয়তা', value: p!.nationality!),
                    const SizedBox(height: 20),
                    Text(
                      'সংক্ষিপ্ত সারাংশ (বাংলা)',
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _summaryBn,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'স্মার্ট সহায়ক বা নিজে লিখুন…',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'সংক্ষিপ্ত সারাংশ (ইংরেজি)',
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _summaryEn,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Generated or edit…',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'দক্ষতা (বাংলা)',
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _skillsBn,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'যেমন: যোগাযোগ, দলীয় কাজ…',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'দক্ষতা (ইংরেজি)',
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _skillsEn,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'যেমন: যোগাযোগ, দলীয় কাজ…',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ক্যারিয়ার উদ্দেশ্য (বাংলা)',
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _objectiveBn,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ক্যারিয়ার লক্ষ্য (ইংরেজি)',
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: PbColors.forest),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _objectiveEn,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('প্রিন্টযোগ্য ফাইল শীঘ্রই—এখন টেক্সট সম্পাদনা ও কপি করতে পারেন।'),
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('প্রিন্ট ফাইল (শীঘ্রই)'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('প্রোফাইল ট্যাব থেকে তথ্য আপডেট করুন।')),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('প্রোফাইলে সম্পাদনা'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CvLine extends StatelessWidget {
  const _CvLine({required this.icon, required this.title, required this.value});
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: PbColors.iconTeal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).hintColor)),
                Text(value, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
