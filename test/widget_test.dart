import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:probashi_bondu/navigation/main_shell.dart';
import 'package:probashi_bondu/services/auth_service.dart';
import 'package:probashi_bondu/services/remittance_repository.dart';
import 'package:probashi_bondu/services/vault_repository.dart';
import 'package:probashi_bondu/state/app_settings.dart';
import 'package:probashi_bondu/state/user_profile_store.dart';
import 'package:probashi_bondu/theme/app_theme.dart';

void main() {
  testWidgets('Main shell builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppSettings()),
          ChangeNotifierProvider(create: (_) => UserProfileStore()),
          ChangeNotifierProvider(create: (_) => AuthService()),
          ChangeNotifierProvider(create: (_) => RemittanceRepository()),
          ChangeNotifierProvider(create: (_) => VaultRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(null),
          home: const MainShell(),
        ),
      ),
    );
    expect(find.text('হোম'), findsWidgets);
  });
}
