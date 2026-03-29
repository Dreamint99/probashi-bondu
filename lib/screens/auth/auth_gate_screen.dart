import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/navigation/main_shell.dart';
import 'package:probashi_bondu/screens/auth/login_screen.dart';
import 'package:probashi_bondu/screens/onboarding/profile_wizard_screen.dart';
import 'package:probashi_bondu/services/auth_service.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/services/vault_repository.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/widgets/pb_splash_layout.dart';

/// ফায়ারবেস ইনিশিয়ালাইজ না হলে অ্যাপ ক্র্যাশ এড়াতে — বাংলায় বার্তা ও পুনঃচেষ্টা।
class _FirebaseInitFailedScreen extends StatelessWidget {
  const _FirebaseInitFailedScreen({
    required this.busy,
    required this.onRetry,
  });

  final bool busy;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.settings_suggest_rounded, size: 56, color: PbColors.iconOrange),
                const SizedBox(height: 20),
                Text(
                  'ক্লাউড সেবা চালু হয়নি',
                  textAlign: TextAlign.center,
                  style: t.titleLarge?.copyWith(color: PbColors.forest, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Text(
                  'ইন্টারনেট সংযোগ চেক করুন। পরে নিচের বোতামে আবার চেষ্টা করুন। সমস্যা থাকলে সাপোর্টে জানান।',
                  textAlign: TextAlign.center,
                  style: t.bodyMedium?.copyWith(color: Theme.of(context).hintColor, height: 1.4),
                ),
                const SizedBox(height: 28),
                if (busy)
                  const CircularProgressIndicator()
                else
                  FilledButton(
                    onPressed: () => onRetry(),
                    style: FilledButton.styleFrom(
                      backgroundColor: PbColors.forest,
                      foregroundColor: PbColors.onForest,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    child: const Text('আবার চেষ্টা করুন', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// লগইন স্টেট ও প্রোফাইল অনুযায়ী রুটিং।
class AuthGateScreen extends StatefulWidget {
  const AuthGateScreen({super.key});

  @override
  State<AuthGateScreen> createState() => _AuthGateScreenState();
}

class _AuthGateScreenState extends State<AuthGateScreen> {
  bool _firebaseRetryBusy = false;

  Future<void> _retryFirebase() async {
    setState(() => _firebaseRetryBusy = true);
    await FirebaseBootstrap.instance.initialize();
    if (FirebaseBootstrap.instance.isReady) {
      await initializeGoogleSignIn();
      if (mounted) context.read<AuthService>().tryAttach();
    }
    if (mounted) setState(() => _firebaseRetryBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!FirebaseBootstrap.instance.isReady) {
      return _FirebaseInitFailedScreen(
        busy: _firebaseRetryBusy,
        onRetry: _retryFirebase,
      );
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const _BrandedSplash();
        }

        final user = snap.data;
        if (user == null) {
          return const _LogoutReset(child: LoginScreen());
        }

        return _SignedInBranch(key: ValueKey<String>(user.uid));
      },
    );
  }
}

class _LogoutReset extends StatefulWidget {
  const _LogoutReset({required this.child});
  final Widget child;

  @override
  State<_LogoutReset> createState() => _LogoutResetState();
}

class _LogoutResetState extends State<_LogoutReset> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<UserProfileStore>().resetSession();
      if (!mounted) return;
      await context.read<RemittanceRepository>().reloadForUserChange();
      if (!mounted) return;
      await context.read<VaultRepository>().reloadForUserChange();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _SignedInBranch extends StatefulWidget {
  const _SignedInBranch({super.key});

  @override
  State<_SignedInBranch> createState() => _SignedInBranchState();
}

class _SignedInBranchState extends State<_SignedInBranch> {
  bool _loading = true;
  bool _hydrateCloudFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pull());
  }

  Future<void> _pull() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _hydrateCloudFailed = false;
    });
    final profileOk = await context.read<UserProfileStore>().hydrateFromFirestore();
    if (!mounted) return;
    await context.read<RemittanceRepository>().reloadForUserChange();
    if (!mounted) return;
    await context.read<VaultRepository>().reloadForUserChange();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _hydrateCloudFailed = !profileOk;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const _BrandedSplash();
    }

    return Consumer<UserProfileStore>(
      builder: (context, store, _) {
        final p = store.savedProfile;
        final complete = p?.hasMinimumProfile ?? false;
        final body = complete || store.authOnboardingSkipped
            ? const MainShell()
            : const ProfileWizardScreen(
                fresh: true,
                afterSubmitGoToPassport: false,
              );

        if (!_hydrateCloudFailed) return body;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: PbColors.pastelOrange.withValues(alpha: 0.92),
              elevation: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.cloud_off_rounded, color: PbColors.iconOrange, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          store.lastHydrateErrorMessage ??
                              'ক্লাউড থেকে প্রোফাইল আনা যায়নি। লোকাল ডেটা দেখানো হচ্ছে।',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: PbColors.forest,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      TextButton(
                        onPressed: _loading ? null : _pull,
                        child: const Text('আবার চেষ্টা'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(child: body),
          ],
        );
      },
    );
  }
}

class _BrandedSplash extends StatelessWidget {
  const _BrandedSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: PbSplashLayout(showProgress: true),
    );
  }
}
