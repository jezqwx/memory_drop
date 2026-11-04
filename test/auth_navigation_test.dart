import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/l10n/app_localizations.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/providers/settings_providers.dart';
import 'package:memory_drop/presentation/screens/create_drop_screen.dart';
import 'package:memory_drop/presentation/screens/edit_profile_screen.dart';
import 'package:memory_drop/presentation/screens/login_screen.dart';
import 'package:memory_drop/presentation/screens/profile_screen.dart';
import 'package:memory_drop/presentation/screens/register_screen.dart';
import 'package:memory_drop/presentation/screens/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_drop_cloud_data_source.dart';
import 'support/fake_drop_local_data_source.dart';

void main() {
  Future<(ProviderContainer, FakeAuthService)> pumpApp(
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthService();
    final cloud = FakeDropCloudDataSource();
    final local = FakeDropLocalDataSource();
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        dropCloudDataSourceProvider.overrideWithValue(cloud),
        dropLocalDataSourceProvider.overrideWithValue(local),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();
    return (container, auth);
  }

  testWidgets(
    'Direct /profile redirects to login and leaves public routes open',
    (tester) async {
      final (container, _) = await pumpApp(tester);
      final router = container.read(appRouterProvider);
      router.go('/profile');
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(ProfileScreen), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/login');

      router.go('/edit-profile');
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsNothing);
      expect(router.routeInformationProvider.value.uri.path, '/login');

      router.go('/create');
      await tester.pumpAndSettle();
      expect(find.byType(CreateDropScreen), findsOneWidget);
    },
  );

  testWidgets('Sign in opens profile, sign out returns to login', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (container, auth) = await pumpApp(tester);
    final router = container.read(appRouterProvider);

    router.go('/profile');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login_email')),
      '  user@example.com  ',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secret123',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('login_password')))
          .obscureText,
      isTrue,
    );
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(auth.signInCalls, 1);
    expect(auth.lastEmail, 'user@example.com');
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/profile');

    await tester.scrollUntilVisible(
      find.text('Выйти из аккаунта'),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Выйти из аккаунта'));
    await tester.pumpAndSettle();
    expect(auth.signOutCalls, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/login');

    router.go('/profile');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Registration validates confirmation and opens profile', (
    tester,
  ) async {
    final (container, auth) = await pumpApp(tester);
    final router = container.read(appRouterProvider);
    router.go('/login');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Зарегистрироваться'));
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, '/register');

    await tester.enterText(
      find.byKey(const Key('register_email')),
      'new@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('register_password')),
      'secret123',
    );
    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      'different',
    );
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(find.text('Пароли не совпадают'), findsOneWidget);
    expect(auth.registerCalls, 0);

    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      'secret123',
    );
    await tester.tap(find.text('Зарегистрироваться'));
    await tester.pumpAndSettle();
    expect(auth.registerCalls, 1);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('new@example.com'), findsOneWidget);

    router.go('/login');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/profile');
    router.go('/register');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/profile');
    router.go('/welcome');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/');
    expect(find.byType(WelcomeScreen), findsNothing);
  });

  testWidgets('Register keeps both password toggles and auth navigation', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    final router = container.read(appRouterProvider);
    router.go('/register');
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);

    final password = find.byKey(const Key('register_password'));
    final confirmation = find.byKey(const Key('register_confirm_password'));
    expect(tester.widget<TextField>(password).obscureText, isTrue);
    expect(tester.widget<TextField>(confirmation).obscureText, isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pump();
    expect(tester.widget<TextField>(password).obscureText, isFalse);
    await tester.tap(find.byIcon(Icons.visibility_outlined).last);
    await tester.pump();
    expect(tester.widget<TextField>(confirmation).obscureText, isFalse);

    final strings = AppLocalizations.of(
      tester.element(find.byType(RegisterScreen)),
    )!;
    await tester.ensureVisible(find.text(strings.signIn));
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.signIn));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    router.go('/register');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('auth_back')));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('Register scrolls with the keyboard in landscape', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (container, _) = await pumpApp(tester);
    container.read(appRouterProvider).go('/register');
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(RegisterScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    final strings = AppLocalizations.of(
      tester.element(find.byType(RegisterScreen)),
    )!;
    await tester.ensureVisible(find.text(strings.createAccount));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Firebase errors are localized without exposing exception text', (
    tester,
  ) async {
    final (container, auth) = await pumpApp(tester);
    container.read(appRouterProvider).go('/login');
    auth.signInError = FirebaseAuthException(
      code: 'invalid-credential',
      message: 'DO NOT SHOW RAW ERROR',
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'user@example.com',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'wrong');
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Неверная почта или пароль'), findsOneWidget);
    expect(find.textContaining('DO NOT SHOW'), findsNothing);
  });

  testWidgets('Sign in disables submit while Firebase request is pending', (
    tester,
  ) async {
    final (container, auth) = await pumpApp(tester);
    container.read(appRouterProvider).go('/login');
    auth.signInGate = Completer<void>();
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'user@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password')),
      'secret123',
    );
    await tester.tap(find.text('Войти'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    auth.signInGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('Welcome opens registration and login', (tester) async {
    final (container, _) = await pumpApp(tester);
    final router = container.read(appRouterProvider);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    router.go('/welcome');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Auth screens toggle and persist the app theme', (tester) async {
    final (container, _) = await pumpApp(tester);
    final router = container.read(appRouterProvider);
    final toggle = find.byKey(const Key('auth_theme_toggle'));

    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(container.read(themeProvider).value, ThemeMode.dark);
    expect(Theme.of(tester.element(toggle)).brightness, Brightness.dark);

    router.go('/login');
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(container.read(themeProvider).value, ThemeMode.light);
    expect(Theme.of(tester.element(toggle)).brightness, Brightness.light);

    router.go('/register');
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(container.read(themeProvider).value, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');
  });

  testWidgets('Google button uses injected service', (tester) async {
    final (container, auth) = await pumpApp(tester);
    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('auth_google_button')));
    await tester.tap(find.byKey(const Key('auth_google_button')));
    await tester.pumpAndSettle();
    expect(auth.googleCalls, 1);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('Google cancellation stays on login without an error', (
    tester,
  ) async {
    final (container, auth) = await pumpApp(tester);
    auth.googleResult = false;
    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('auth_google_button')));
    await tester.tap(find.byKey(const Key('auth_google_button')));
    await tester.pumpAndSettle();
    expect(auth.googleCalls, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('Не удалось войти через Google'), findsNothing);
  });

  testWidgets('Google error is localized', (tester) async {
    final (container, auth) = await pumpApp(tester);
    auth.googleError = StateError('RAW GOOGLE ERROR');
    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('auth_google_button')));
    await tester.tap(find.byKey(const Key('auth_google_button')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Не удалось войти через Google'),
      findsOneWidget,
    );
    expect(find.textContaining('RAW GOOGLE ERROR'), findsNothing);
  });

  testWidgets('Login shows persistent session status and password visibility', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth_persistence_status')), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);

    final password = find.byKey(const Key('login_password'));
    expect(tester.widget<TextField>(password).obscureText, isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(tester.widget<TextField>(password).obscureText, isFalse);

    await tester.tap(find.byKey(const Key('auth_back')));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('Login remains scrollable with a landscape keyboard', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(844, 390));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final (container, _) = await pumpApp(tester);
    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(LoginScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    await tester.ensureVisible(find.byKey(const Key('auth_google_button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Password reset shows progress and a localized error', (
    tester,
  ) async {
    final (container, auth) = await pumpApp(tester);
    auth.resetGate = Completer<void>();
    auth.resetError = FirebaseAuthException(
      code: 'invalid-email',
      message: 'RAW RESET ERROR',
    );
    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();
    final strings = AppLocalizations.of(
      tester.element(find.byType(LoginScreen)),
    )!;

    await tester.tap(find.text(strings.forgotPassword));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reset_email')),
      'person@example.com',
    );
    await tester.tap(find.text(strings.sendResetEmail));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, strings.close))
          .onPressed,
      isNull,
    );

    auth.resetGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text(strings.authInvalidEmail), findsOneWidget);
    expect(find.textContaining('RAW RESET ERROR'), findsNothing);
  });

  testWidgets('Password reset sends a valid email through injected service', (
    tester,
  ) async {
    final (container, auth) = await pumpApp(tester);
    container.read(appRouterProvider).go('/login');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Забыли пароль?'));
    await tester.tap(find.text('Забыли пароль?'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reset_email')),
      'person@example.com',
    );
    await tester.tap(find.text('Отправить письмо'));
    await tester.pumpAndSettle();
    expect(auth.resetCalls, 1);
    expect(auth.resetEmail, 'person@example.com');
    expect(find.textContaining('Письмо для восстановления'), findsOneWidget);
  });
}
