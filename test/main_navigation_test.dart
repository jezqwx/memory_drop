import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';

class _TestDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [
    MemoryDrop(
      id: '2',
      title: 'Воспоминание об университете',
      location: 'AlmaU',
      locked: false,
    ),
  ];
}

void main() {
  for (final width in [320.0, 390.0, 412.0, 600.0]) {
    for (final language in ['ru', 'en']) {
      for (final textScale in width == 320 ? [1.0] : [1.0, 1.3]) {
        testWidgets(
          'Подписи навигации в одну строку: $width, $language, $textScale',
          (tester) async {
            await tester.binding.setSurfaceSize(Size(width, 844));
            addTearDown(() => tester.binding.setSurfaceSize(null));
            tester.binding.platformDispatcher.textScaleFactorTestValue =
                textScale;
            addTearDown(
              tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
            );
            SharedPreferences.setMockInitialValues({'language_code': language});
            final auth = FakeAuthService(initialEmail: 'user@example.com');
            addTearDown(auth.dispose);
            final container = ProviderContainer(
              overrides: [authServiceProvider.overrideWithValue(auth)],
            );
            addTearDown(container.dispose);

            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: const MemoryDropApp(),
              ),
            );
            await tester.pumpAndSettle();

            final bar = find.byType(NavigationBar);
            expect(bar, findsOneWidget);
            final destinations = tester.widget<NavigationBar>(bar).destinations;
            expect(destinations, hasLength(5));
            for (final destination in destinations) {
              final label = (destination as NavigationDestination).label;
              if (label.isEmpty) continue;
              final text = find.descendant(of: bar, matching: find.text(label));
              final paragraph =
                  tester.renderObject(text.first) as RenderParagraph;
              final singleLine = TextPainter(
                text: paragraph.text,
                textDirection: paragraph.textDirection,
                textScaler: paragraph.textScaler,
              )..layout();
              expect(
                paragraph.size.height,
                lessThan(singleLine.height + 1),
                reason:
                    '$width $language: $label, rendered ${paragraph.size}, single ${singleLine.size}',
              );
              singleLine.dispose();
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets(
    'Вкладки сохраняют состояние, детали и настройки открываются поверх',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final auth = FakeAuthService(initialEmail: 'user@example.com');
      addTearDown(auth.dispose);
      final container = ProviderContainer(
        overrides: [
          dropsProvider.overrideWith(_TestDropsNotifier.new),
          authServiceProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);
      container.read(appRouterProvider).go('/');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> openTab(int index) async {
        if (index == 2) {
          await tester.tap(find.byKey(const Key('create-navigation-button')));
        } else {
          await tester.tap(
            find
                .descendant(
                  of: find.byType(NavigationBar),
                  matching: find.byType(NavigationDestination),
                )
                .at(index),
          );
        }
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          index,
        );
      }

      await openTab(1);
      await tester.enterText(find.byType(TextField), 'уни');
      await tester.pump(const Duration(milliseconds: 550));
      await tester.pumpAndSettle();

      await openTab(2);
      await openTab(3);
      await openTab(0);
      await openTab(1);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'уни',
      );

      await tester.tap(find.text('Воспоминание об университете'));
      await tester.pumpAndSettle();
      expect(find.text('AlmaU'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );

      await openTab(0);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Настройки'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
    },
  );
}
