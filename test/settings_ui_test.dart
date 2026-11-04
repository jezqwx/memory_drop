import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/settings_providers.dart';
import 'package:memory_drop/presentation/screens/language_settings_screen.dart';
import 'package:memory_drop/presentation/screens/help_screen.dart';
import 'package:memory_drop/presentation/screens/about_screen.dart';
import 'package:memory_drop/presentation/screens/notifications_screen.dart';
import 'package:memory_drop/presentation/screens/privacy_screen.dart';
import 'package:memory_drop/presentation/screens/settings_screen.dart';
import 'package:memory_drop/presentation/screens/theme_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';

void main() {
  testWidgets('Settings changes theme and language with immediate selection', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'dark',
      'language_code': 'ru',
    });
    final auth = FakeAuthService(initialEmail: 'user@example.com');
    addTearDown(auth.dispose);
    final container = ProviderContainer(
      overrides: [authServiceProvider.overrideWithValue(auth)],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    router.go('/settings');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Уведомления'), findsOneWidget);
    expect(find.text('Конфиденциальность'), findsOneWidget);
    await tester.tap(find.text('Тема'));
    await tester.pumpAndSettle();
    expect(find.byType(ThemeSettingsScreen), findsOneWidget);

    Finder selectedTheme(String name) => find.descendant(
      of: find.byKey(Key('theme_option_$name')),
      matching: find.byIcon(Icons.check_rounded),
    );
    expect(selectedTheme('dark'), findsOneWidget);
    for (final mode in [ThemeMode.light, ThemeMode.dark, ThemeMode.system]) {
      await tester.tap(find.byKey(Key('theme_option_${mode.name}')));
      await tester.pumpAndSettle();
      expect(container.read(themeProvider).value, mode);
      expect(selectedTheme(mode.name), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Язык'));
    await tester.pumpAndSettle();
    expect(find.byType(LanguageSettingsScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('language_option_en')));
    await tester.pumpAndSettle();
    expect(container.read(languageProvider).value, 'en');
    expect(
      find.descendant(
        of: find.byKey(const Key('language_option_en')),
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(find.text('Language'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'system');
    expect(prefs.getString('language_code'), 'en');

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.byKey(const Key('notifications_enabled')), findsOneWidget);
    await tester.tap(find.byKey(const Key('notifications_enabled')));
    await tester.pumpAndSettle();
    expect(prefs.getBool('in_app_notifications_enabled'), false);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('About the app'));
    await tester.pumpAndSettle();
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text('Sync'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyScreen), findsOneWidget);
    expect(find.text('Cloud memories'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Help and support'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpScreen), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    await tester.scrollUntilVisible(find.text("Can't save a memory?"), 200);
    expect(find.text("Can't save a memory?"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (size, mode, language) in [
    (const Size(390, 844), ThemeMode.dark, 'ru'),
    (const Size(412, 915), ThemeMode.light, 'en'),
    (const Size(768, 1024), ThemeMode.dark, 'en'),
    (const Size(1024, 768), ThemeMode.light, 'ru'),
    (const Size(844, 390), ThemeMode.dark, 'ru'),
  ]) {
    testWidgets(
      'Settings screens fit ${size.width}x${size.height}, ${mode.name}, $language',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        SharedPreferences.setMockInitialValues({
          'theme_mode': mode.name,
          'language_code': language,
        });
        final auth = FakeAuthService(initialEmail: 'user@example.com');
        addTearDown(auth.dispose);
        final container = ProviderContainer(
          overrides: [authServiceProvider.overrideWithValue(auth)],
        );
        addTearDown(container.dispose);
        final router = container.read(appRouterProvider);
        router.go('/settings');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MemoryDropApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (size == const Size(844, 390)) {
          final scrollable = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          expect(scrollable.position.maxScrollExtent, greaterThan(0));
        }

        await tester.tap(find.text(language == 'ru' ? 'Тема' : 'Theme'));
        await tester.pumpAndSettle();
        expect(find.byType(ThemeSettingsScreen), findsOneWidget);
        expect(find.byKey(const Key('theme_option_light')), findsOneWidget);
        expect(find.byKey(const Key('theme_option_dark')), findsOneWidget);
        expect(find.byKey(const Key('theme_option_system')), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        await tester.tap(find.text(language == 'ru' ? 'Язык' : 'Language'));
        await tester.pumpAndSettle();
        expect(find.byType(LanguageSettingsScreen), findsOneWidget);
        expect(find.byKey(const Key('language_option_ru')), findsOneWidget);
        expect(find.byKey(const Key('language_option_en')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
