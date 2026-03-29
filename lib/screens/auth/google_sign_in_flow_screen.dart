import 'package:flutter/material.dart';
import 'package:probashi_bondu/navigation/main_shell.dart';
import 'package:probashi_bondu/screens/onboarding/profile_wizard_screen.dart';

class GoogleSignInFlowScreen extends StatefulWidget {
  const GoogleSignInFlowScreen({super.key});

  @override
  State<GoogleSignInFlowScreen> createState() => _GoogleSignInFlowScreenState();
}

class _GoogleSignInFlowScreenState extends State<GoogleSignInFlowScreen> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepData(
        title: 'গুগল অ্যাকাউন্ট',
        body: 'গুগল সাইন-ইন বাটনে ট্যাপ করলে ডিভাইসের অ্যাকাউন্ট পিকার খুলবে। Firebase Auth + google_sign_in দিয়ে পরে সংযুক্ত করুন।',
        icon: Icons.account_circle_outlined,
      ),
      _StepData(
        title: 'অনুমতি',
        body: 'ইমেইল ও প্রোফাইল তথ্য পড়ার অনুমতি দিন। আমরা শুধু সাইন-ইন যাচাইয়ের জন্য এটি ব্যবহার করব।',
        icon: Icons.verified_user_outlined,
      ),
      _StepData(
        title: 'প্রোফাইল সম্পূর্ণ করুন',
        body: 'প্রথমবার লগইনে মাল্টি-স্টেপ প্রোফাইল উইজার্ড দেখানো যেতে পারে।',
        icon: Icons.edit_note_rounded,
      ),
    ];
    final s = steps[_step];
    return Scaffold(
      appBar: AppBar(title: const Text('গুগল সাইন-ইন')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: List.generate(steps.length, (i) {
                final active = i <= _step;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: LinearProgressIndicator(
                      value: active ? 1 : 0.15,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            Icon(s.icon, size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 20),
            Text(s.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(s.body, style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
            const Spacer(),
            if (_step < steps.length - 1)
              FilledButton(
                onPressed: () => setState(() => _step++),
                child: const Text('পরবর্তী'),
              )
            else ...[
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => const ProfileWizardScreen()),
                  );
                },
                child: const Text('প্রোফাইল উইজার্ডে যান'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(builder: (_) => const MainShell()),
                    (r) => false,
                  );
                },
                child: const Text('ইতিমধ্যে প্রোফাইল আছে — হোমে যান'),
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _StepData {
  _StepData({required this.title, required this.body, required this.icon});
  final String title;
  final String body;
  final IconData icon;
}
