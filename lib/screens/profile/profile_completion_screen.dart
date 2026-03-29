import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/screens/onboarding/profile_wizard_screen.dart';
import 'package:probashi_bondu/screens/profile/edit_profile_screen.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/profile_completion.dart';

/// চেকলিস্ট + দ্রুত কাজ — কী বাকি তা স্পষ্ট।
class ProfileCompletionScreen extends StatelessWidget {
  const ProfileCompletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Consumer<UserProfileStore>(
      builder: (context, store, _) {
        final p = store.savedProfile;
        final items = profileCompletionItems(p);
        final pct = profileCompletionPercent(p);
        final done = profileIsComplete(p);

        return Scaffold(
          backgroundColor: PbColors.pageBackground,
          appBar: AppBar(
            title: const Text('প্রোফাইল সম্পূর্ণতা'),
            centerTitle: false,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: PbColors.pastelGreen.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.fact_check_rounded, color: PbColors.iconGreen, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                done ? 'সব ঠিক আছে' : 'আরও কিছু বাকি',
                                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: PbColors.forest),
                              ),
                              Text(
                                done
                                    ? 'ড্যাশবোর্ড পুরো শক্তিতে কাজ করবে'
                                    : 'নিচের তালিকা অনুযায়ী ধাপে ধাপে বা ফর্মে পূরণ করুন',
                                style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.35),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (pct / 100).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: PbColors.pastelTeal.withValues(alpha: 0.35),
                        color: PbColors.forest,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$pct% সম্পন্ন',
                      style: t.labelLarge?.copyWith(color: PbColors.forestMuted, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'তালিকা',
                style: t.titleSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              ...items.map((e) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: e.done ? PbColors.pastelGreen : PbColors.cardStroke,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          e.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: e.done ? PbColors.iconGreen : PbColors.textMuted,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e.label,
                            style: t.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: e.done ? PbColors.textMuted : PbColors.forest,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileWizardScreen(prefillFromSaved: true),
                    ),
                  );
                },
                icon: const Icon(Icons.auto_awesome_motion_rounded),
                label: const Text('উইজার্ডে সম্পাদনা', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  foregroundColor: PbColors.forest,
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const EditProfileScreen()),
                  );
                },
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('ফর্মে দ্রুত এডিট', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        );
      },
    );
  }
}
