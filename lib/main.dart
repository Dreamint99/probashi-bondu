import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/screens/auth/auth_gate_screen.dart';
import 'package:probashi_bondu/services/ai_chat_repository.dart';
import 'package:probashi_bondu/services/auth_service.dart';
import 'package:probashi_bondu/services/embassy_repository.dart';
import 'package:probashi_bondu/services/firebase_bootstrap.dart';
import 'package:probashi_bondu/services/loan_ledger_repository.dart';
import 'package:probashi_bondu/services/probashi_expense_repository.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/services/savings_goal_repository.dart';
import 'package:probashi_bondu/services/vault_repository.dart';
import 'package:probashi_bondu/state/app_settings.dart';
import 'package:probashi_bondu/services/notifications/notification_inbox_store.dart';
import 'package:probashi_bondu/services/notifications/smart_local_notification_service.dart';
import 'package:probashi_bondu/state/notification_prefs_store.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/app_theme.dart';
import 'package:probashi_bondu/widgets/notification_reschedule_host.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SmartLocalNotificationService.instance.init();
  try {
    await dotenv.load(fileName: 'assets/env/gemini.env');
  } catch (e, st) {
    debugPrint('gemini.env load skipped: $e\n$st');
  }
  await FirebaseBootstrap.instance.initialize();
  if (FirebaseBootstrap.instance.isReady) {
    await initializeGoogleSignIn();
  }
  final authService = AuthService();
  authService.tryAttach();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettings()),
        ChangeNotifierProvider(create: (_) => NotificationPrefsStore()),
        ChangeNotifierProvider(create: (_) => NotificationInboxStore()),
        ChangeNotifierProvider(create: (_) => UserProfileStore()),
        ChangeNotifierProvider<AuthService>.value(value: authService),
        ChangeNotifierProvider(create: (_) => RemittanceRepository()),
        ChangeNotifierProvider(create: (_) => ProbashiExpenseRepository()),
        ChangeNotifierProvider(create: (_) => SavingsGoalRepository()),
        ChangeNotifierProvider(create: (_) => LoanLedgerRepository()),
        ChangeNotifierProvider(create: (_) => VaultRepository()),
        ChangeNotifierProvider(create: (_) => AiChatRepository()),
        ChangeNotifierProvider(create: (_) => EmbassyRepository()),
      ],
      child: const ProbashiBonduApp(),
    ),
  );
}

class ProbashiBonduApp extends StatelessWidget {
  const ProbashiBonduApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return MaterialApp(
      title: 'প্রবাসী বন্ধু',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(null),
      themeMode: ThemeMode.light,
      builder: (context, child) => NotificationRescheduleHost(child: child ?? const SizedBox.shrink()),
      locale: settings.locale,
      supportedLocales: const [Locale('bn', 'BD')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AuthGateScreen(),
    );
  }
}
