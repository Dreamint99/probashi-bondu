import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/services/auth_service.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/utils/auth_error_messages_bn.dart';
import 'package:probashi_bondu/utils/user_facing_error_bn.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_name.text.trim().length < 2) {
      setState(() => _error = 'আপনার নাম লিখুন');
      return;
    }
    final emailTrim = _email.text.trim();
    if (emailTrim.isEmpty || !emailTrim.contains('@')) {
      setState(() => _error = 'সঠিক ইমেইল লিখুন');
      return;
    }
    if (_pass.text.length < 6) {
      setState(() => _error = 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষর');
      return;
    }
    if (_pass.text != _pass2.text) {
      setState(() => _error = 'পাসওয়ার্ড দুটো মিলছে না');
      return;
    }

    setState(() => _busy = true);
    try {
      final cred = await context.read<AuthService>().registerWithEmailPassword(
            email: emailTrim,
            password: _pass.text,
          );
      await cred.user?.updateDisplayName(_name.text.trim());
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'রেজিস্ট্রেশন হয়নি',
          message: authErrorMessageBn(e),
        );
      }
    } catch (e) {
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'রেজিস্ট্রেশন হয়নি',
          message: userFacingErrorMessageBn(e),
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
            child: Container(
              color: PbColors.forest,
              padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 12, 24, 24),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: PbColors.onForest),
                    onPressed: _busy ? null : () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'নতুন অ্যাকাউন্ট',
                      style: t.titleLarge?.copyWith(color: PbColors.onForest, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'কয়েক সেকেন্ডেই শেষ',
                    style: t.headlineSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'একই ইমেইল দিয়ে পরে লগইন করবেন।',
                    style: t.bodySmall?.copyWith(color: Theme.of(context).hintColor),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'পুরো নাম'),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'ইমেইল'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pass,
                    decoration: const InputDecoration(labelText: 'পাসওয়ার্ড (কমপক্ষে ৬ অক্ষর)'),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pass2,
                    decoration: const InputDecoration(labelText: 'পাসওয়ার্ড নিশ্চিত করুন'),
                    obscureText: true,
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_busy ? 'অপেক্ষা করুন…' : 'রেজিস্টার করুন'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
