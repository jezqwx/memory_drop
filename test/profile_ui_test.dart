import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/screens/edit_profile_screen.dart';
import 'package:memory_drop/presentation/screens/help_screen.dart';
import 'package:memory_drop/presentation/screens/language_settings_screen.dart';
import 'package:memory_drop/presentation/screens/profile_screen.dart';
import 'package:memory_drop/presentation/screens/settings_screen.dart';
import 'package:memory_drop/presentation/screens/theme_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';

class _ProfileDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [
    MemoryDrop(
      id: '1',
      title: 'First',
      location: 'Almaty',
      locked: false,
      isFavorite: true,
    ),
    MemoryDrop(id: '2', title: 'Second', location: 'Almaty', locked: false),
    MemoryDrop(id: '3', title: 'Third', location: 'Astana', locked: true),
  ];
}

void main() {
  testWidgets(
    'Profile shows real values and opens settings, language, theme and help',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({
        'theme_mode': 'dark',
        'language_code': 'ru',
      });
      final auth = FakeAuthService(initialEmail: 'alice@example.com');
      addTearDown(auth.dispose);
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          dropsProvider.overrideWith(_ProfileDropsNotifier.new),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);
      router.go('/profile');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('alice@example.com'), findsOneWidget);
      expect(find.text('Alice'), findsOneWidget);
      for (final (key, count) in [
        ('profile_stat_total', '3'),
        ('profile_stat_favorites', '1'),
        ('profile_stat_open', '2'),
      ]) {
        expect(
          find.descendant(of: find.byKey(Key(key)), matching: find.text(count)),
          findsOneWidget,
        );
      }
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        3,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('profile_menu_language')),
          matching: find.text('Русский'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('profile_menu_theme')),
          matching: find.text('Тёмная'),
        ),
        findsOneWidget,
      );
      double chevronRight(String key) => tester
          .getTopRight(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.byIcon(Icons.chevron_right_rounded),
            ),
          )
          .dx;
      final settingsChevronRight = chevronRight('profile_menu_settings');
      expect(
        chevronRight('profile_menu_language'),
        closeTo(settingsChevronRight, 0.5),
      );
      expect(
        chevronRight('profile_menu_theme'),
        closeTo(settingsChevronRight, 0.5),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('profile_edit_button')));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('profile_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Заполните это поле'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('profile_name_field')),
        'Alice Adams',
      );
      await tester.tap(find.byKey(const Key('profile_save_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Alice Adams'), findsOneWidget);
      expect(auth.updateDisplayNameCalls, 1);

      auth.updateDisplayNameError = FirebaseAuthException(
        code: 'network-request-failed',
      );
      await tester.tap(find.byKey(const Key('profile_edit_button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('profile_name_field')),
        'Another name',
      );
      await tester.tap(find.byKey(const Key('profile_save_button')));
      await tester.pumpAndSettle();
      expect(find.byType(EditProfileScreen), findsOneWidget);
      expect(
        find.text('Нет соединения. Проверьте интернет и повторите попытку'),
        findsOneWidget,
      );
      auth.updateDisplayNameError = null;
      await tester.tap(find.byKey(const Key('settings_back')));
      await tester.pumpAndSettle();
      expect(find.text('Alice Adams'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_menu_settings')));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile_menu_language')));
      await tester.pumpAndSettle();
      expect(find.byType(LanguageSettingsScreen), findsOneWidget);
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('profile_menu_language')),
          matching: find.text('English'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('profile_menu_theme')));
      await tester.pumpAndSettle();
      expect(find.byType(ThemeSettingsScreen), findsOneWidget);
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('profile_menu_theme')),
          matching: find.text('Light'),
        ),
        findsOneWidget,
      );
      expect(
        Theme.of(tester.element(find.byType(ProfileScreen))).brightness,
        Brightness.light,
      );

      await tester.tap(find.byKey(const Key('profile_menu_help')));
      await tester.pumpAndSettle();
      expect(find.byType(HelpScreen), findsOneWidget);
      expect(find.text('Favorites offline'), findsOneWidget);
      expect(tester.takeException(), isNull);
      router.go('/');
      await tester.pumpAndSettle();
      expect(find.text('Hello, Alice Adams'), findsOneWidget);
      auth.setUser('bob@example.com', uid: 'bob');
      await tester.pumpAndSettle();
      router.go('/profile');
      await tester.pumpAndSettle();
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Alice Adams'), findsNothing);
    },
  );
}
