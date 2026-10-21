import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/screens/create_drop_screen.dart';
import 'package:memory_drop/presentation/screens/login_screen.dart';
import 'package:memory_drop/presentation/screens/profile_screen.dart';
import 'package:memory_drop/presentation/screens/register_screen.dart';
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

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Профиль'),
      ),
    );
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
      find.text('Выйти'),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Выйти'));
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

    await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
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
}
