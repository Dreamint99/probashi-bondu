import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/screens/auth/register_screen.dart';
import 'package:probashi_bondu/services/auth_service.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/widgets/pb_brand_wordmark.dart';
import 'package:probashi_bondu/utils/auth_error_messages_bn.dart';
import 'package:probashi_bondu/utils/user_facing_error_bn.dart';
import 'package:probashi_bondu/widgets/pb_bangla_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _fieldError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _validateFields() {
    if (_email.text.trim().isEmpty) {
      setState(() => _fieldError = 'ইমেইল লিখুন');
      return false;
    }
    if (!_email.text.contains('@')) {
      setState(() => _fieldError = 'সঠিক ইমেইল ফরম্যাট লিখুন');
      return false;
    }
    if (_password.text.length < 6) {
      setState(() => _fieldError = 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে');
      return false;
    }
    setState(() => _fieldError = null);
    return true;
  }

  Future<void> _emailLogin() async {
    if (!_validateFields()) return;
    setState(() {
      _busy = true;
      _fieldError = null;
    });
    try {
      await context.read<AuthService>().signInWithEmailPassword(
            email: _email.text,
            password: _password.text,
          );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'লগইন হয়নি',
          message: authErrorMessageBn(e),
        );
      }
    } catch (e) {
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'লগইন হয়নি',
          message: userFacingErrorMessageBn(e),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _googleLogin() async {
    setState(() => _busy = true);
    try {
      await context.read<AuthService>().signInWithGoogle();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'aborted-by-user') return;
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'গুগল সাইন-ইন',
          message: authErrorMessageBn(e),
        );
      }
    } catch (e) {
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'গুগল সাইন-ইন',
          message: userFacingErrorMessageBn(e),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final ctrl = TextEditingController(text: _email.text);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'পাসওয়ার্ড রিসেট',
            style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                  color: PbColors.forest,
                  fontWeight: FontWeight.w800,
                ),
          ),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'ইমেইল',
              hintText: 'আপনার অ্যাকাউন্টের ইমেইল',
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('বাতিল')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('পাঠান')),
          ],
        );
      },
    );
    if (ok != true || !mounted) {
      ctrl.dispose();
      return;
    }
    final em = ctrl.text.trim();
    ctrl.dispose();
    if (em.isEmpty || !em.contains('@')) {
      await pbShowBanglaAlert(
        context: context,
        title: 'ইমেইল লাগবে',
        message: 'সঠিক ইমেইল লিখুন।',
      );
      return;
    }
    try {
      await context.read<AuthService>().sendPasswordResetEmail(em);
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'ইমেইল পাঠানো হয়েছে',
          message: 'আপনার ইনবক্স চেক করুন। স্প্যাম ফোল্ডারও দেখতে পারেন।',
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        await pbShowBanglaAlert(
          context: context,
          title: 'পাঠানো যায়নি',
          message: authErrorMessageBn(e),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Stack(
      children: [
        Scaffold(
          backgroundColor: PbColors.pageBackground,
          body: Column(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                child: Container(
                  width: double.infinity,
                  color: PbColors.forest,
                  padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 16, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PbBrandTitleBn(fontSize: 26, height: 1.12),
                      const SizedBox(height: 10),
                      Text(
                        'প্রবাস জীবনের স্মার্ট সঙ্গী',
                        style: t.bodyLarge?.copyWith(color: PbColors.salam),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('স্বাগতম', style: t.headlineSmall?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(
                        'ইমেইল বা গুগল দিয়ে প্রবেশ করুন',
                        style: t.bodyLarge?.copyWith(color: Theme.of(context).hintColor),
                      ),
                      if (_fieldError != null) ...[
                        const SizedBox(height: 12),
                        Text(_fieldError!, style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
                      ],
                      const SizedBox(height: 28),
                      TextField(
                        controller: _email,
                        decoration: const InputDecoration(labelText: 'ইমেইল'),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _password,
                        decoration: const InputDecoration(labelText: 'পাসওয়ার্ড'),
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _emailLogin(),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _busy ? null : _forgotPassword,
                          child: const Text('পাসওয়ার্ড ভুলে গেছেন?'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _busy ? null : _emailLogin,
                        child: const Text('লগইন'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _googleLogin,
                        icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                        label: const Text('গুগল দিয়ে চালিয়ে যান'),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('নতুন?', style: t.bodySmall),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
                                );
                              },
                        child: const Text('অ্যাকাউন্ট তৈরি করুন'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_busy)
          const ModalBarrier(dismissible: false, color: Color(0x33000000)),
        if (_busy)
          const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('অপেক্ষা করুন…'),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
