import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocka/core/errors/exceptions.dart';
import 'package:stocka/core/theme/app_theme.dart';
import 'package:stocka/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:stocka/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:stocka/features/auth/presentation/controllers/auth_controller.dart';
import 'package:stocka/features/auth/presentation/pages/login_page.dart';
import 'package:stocka/features/auth/presentation/pages/signup_page.dart';
import 'package:stocka/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:stocka/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:stocka/features/settings/presentation/controllers/settings_controller.dart';

void main() {
  group('AuthLocalDataSource', () {
    test('registers user with salted hash, remembers email, resets password',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final repo = AuthRepositoryImpl(AuthLocalDataSource(prefs));

      final user = await repo.register(
        fullName: 'Aarav Patel',
        email: 'Aarav@Stocka.App',
        phoneNumber: '+1 555 019 2834',
        password: 'secret123',
        businessName: 'Oak & Brass',
        rememberMe: true,
      );
      expect(user.email, 'aarav@stocka.app');
      expect(user.phoneNumber, '+1 555 019 2834');
      expect(await repo.getRememberedEmail(), 'aarav@stocka.app');

      // Duplicate account rejected
      expect(
        () => repo.register(
          fullName: 'Other User',
          email: 'aarav@stocka.app',
          password: 'password99',
        ),
        throwsA(isA<DuplicateEntryException>()),
      );

      // Wrong password rejected
      expect(
        () => repo.login(
          email: 'aarav@stocka.app',
          password: 'wrongpassword',
          rememberMe: false,
        ),
        throwsA(isA<ValidationException>()),
      );

      // Password reset updates salted hash
      await repo.resetPassword(
        email: 'aarav@stocka.app',
        newPassword: 'newpassword456',
      );
      final loggedIn = await repo.login(
        email: 'aarav@stocka.app',
        password: 'newpassword456',
        rememberMe: false,
      );
      expect(loggedIn.fullName, 'Aarav Patel');
      expect(await repo.getCurrentSession(), isNull);
    });
  });

  group('LoginPage UI', () {
    testWidgets('validates form, toggles password, opens Forgot Password & SignUp',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final authCtrl = AuthController(
        AuthRepositoryImpl(AuthLocalDataSource(prefs)),
      );
      final settingsCtrl = SettingsController(
        SettingsRepositoryImpl(SettingsLocalDataSource(prefs)),
      );
      await authCtrl.loadSession();
      await settingsCtrl.load();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthController>.value(value: authCtrl),
            ChangeNotifierProvider<SettingsController>.value(
              value: settingsCtrl,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const LoginPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Trigger validation on empty fields
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);

      // Toggle show/hide password
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      // Open Forgot password sheet
      await tester.tap(find.text('Forgot password?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset Password'), findsOneWidget);
      Navigator.of(tester.element(find.text('Reset Password'))).pop();
      await tester.pumpAndSettle();

      // Navigate to Sign Up page and validate fields
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.byType(SignUpPage), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(find.text('Register'), findsOneWidget);

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Phone number is required'), findsOneWidget);
    });
  });
}
