import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/screens/drop_details_screen.dart';
import 'package:memory_drop/presentation/screens/fullscreen_image_view.dart';
import 'package:memory_drop/presentation/screens/location_picker_screen.dart';
import 'package:memory_drop/presentation/widgets/drop_photo.dart';
import 'package:memory_drop/presentation/widgets/memory_map_preview.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_drop_cloud_data_source.dart';
import 'support/fake_drop_local_data_source.dart';

class _AdaptiveDropNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => [
    MemoryDrop(
      id: 'adaptive',
      title: 'A very long memory title that needs to wrap across several lines',
      message: List.filled(18, 'This evening is worth remembering.').join(' '),
      location:
          'A very long location name in Almaty, Kazakhstan that wraps safely',
      locked: false,
      createdAt: DateTime.utc(2026, 10, 20),
      latitude: 43.238949,
      longitude: 76.889709,
    ),
  ];
}

void main() {
  final layouts = <(Size, String, String)>[
    (const Size(390, 844), 'dark', 'ru'),
    (const Size(412, 915), 'light', 'en'),
    (const Size(768, 1024), 'dark', 'en'),
    (const Size(1024, 768), 'light', 'ru'),
    (const Size(844, 390), 'dark', 'ru'),
  ];
  for (final (size, theme, language) in layouts) {
    testWidgets(
      'Details with map fits ${size.width}x${size.height}, $theme, $language',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        SharedPreferences.setMockInitialValues({
          'theme_mode': theme,
          'language_code': language,
        });
        final auth = FakeAuthService(initialEmail: 'owner@example.com');
        addTearDown(auth.dispose);
        final container = ProviderContainer(
          overrides: [
            authServiceProvider.overrideWithValue(auth),
            dropsProvider.overrideWith(_AdaptiveDropNotifier.new),
            locationTileLayerProvider.overrideWithValue(
              const ColoredBox(color: Colors.black12),
            ),
          ],
        );
        addTearDown(container.dispose);
        final router = container.read(appRouterProvider);
        router.go('/drops/adaptive');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MemoryDropApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DropDetailsScreen), findsOneWidget);
        expect(find.byType(MemoryMapPreview), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (size.height < 500) {
          final list = tester.state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(DropDetailsScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(list.position.maxScrollExtent, greaterThan(0));
        }
      },
    );
  }

  testWidgets(
    'Details opens local photo and read-only map; hides map without coordinates',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({
        'theme_mode': 'dark',
        'language_code': 'en',
      });
      final auth = FakeAuthService(initialEmail: 'owner@example.com');
      final cloud = FakeDropCloudDataSource();
      final local = FakeDropLocalDataSource();
      addTearDown(auth.dispose);
      final photo = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScL/nwAAAABJRU5ErkJggg==',
      );
      cloud.seed(
        'test-user',
        MemoryDropModel(
          id: 'with-map',
          title: 'Lake evening',
          message: 'A long remembered evening.',
          location: 'Almaty, Kazakhstan',
          locked: false,
          createdAt: DateTime.utc(2026, 10, 20),
          latitude: 43.238949,
          longitude: 76.889709,
        ),
      );
      cloud.seed(
        'test-user',
        const MemoryDropModel(
          id: 'without-map',
          title: 'No coordinates',
          message: 'Private memory',
          location: 'Somewhere',
          locked: false,
        ),
      );
      await local.saveDrops('test-user', [
        MemoryDropModel(id: 'with-map', localPhotoBase64: base64Encode(photo)),
      ]);
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          dropCloudDataSourceProvider.overrideWithValue(cloud),
          dropLocalDataSourceProvider.overrideWithValue(local),
          locationTileLayerProvider.overrideWithValue(
            const ColoredBox(color: Colors.black12),
          ),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(appRouterProvider);
      router.go('/drops/with-map');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DropDetailsScreen), findsOneWidget);
      expect(find.text('Lake evening'), findsOneWidget);
      expect(find.text('A long remembered evening.'), findsOneWidget);
      expect(find.text('Open'), findsOneWidget);
      expect(find.byType(MemoryMapPreview), findsOneWidget);
      expect(
        tester.widget<DropPhoto>(find.byType(DropPhoto).first).drop.photoBytes,
        isNotNull,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('drop_hero_image')));
      await tester.pumpAndSettle();
      expect(find.byType(FullScreenImageView), findsOneWidget);
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byType(Hero), findsWidgets);
      expect(
        tester.widget<DropPhoto>(find.byType(DropPhoto).first).fit,
        BoxFit.contain,
      );
      final zoom = find.descendant(
        of: find.byType(InteractiveViewer),
        matching: find.byType(Transform),
      );
      final firstFinger = await tester.startGesture(
        const Offset(150, 420),
        pointer: 1,
      );
      final secondFinger = await tester.startGesture(
        const Offset(240, 420),
        pointer: 2,
      );
      await firstFinger.moveTo(const Offset(90, 420));
      await secondFinger.moveTo(const Offset(300, 420));
      await tester.pump();
      expect(
        tester.widget<Transform>(zoom.first).transform.storage[0],
        greaterThan(1),
      );
      await firstFinger.up();
      await secondFinger.up();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fullscreen_image_close')));
      await tester.pumpAndSettle();
      expect(find.byType(DropDetailsScreen), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('show_on_map')));
      await tester.tap(find.byKey(const Key('show_on_map')));
      await tester.pumpAndSettle();
      expect(find.byType(LocationPickerScreen), findsOneWidget);
      final picker = tester.widget<LocationPickerScreen>(
        find.byType(LocationPickerScreen),
      );
      expect(picker.viewSelection?.latitude, 43.238949);
      expect(picker.viewSelection?.longitude, 76.889709);
      expect(find.byKey(const Key('location_search')), findsNothing);
      expect(find.byKey(const Key('select_location')), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      router.go('/drops/without-map');
      await tester.pumpAndSettle();
      expect(find.text('No coordinates'), findsOneWidget);
      expect(find.byType(MemoryMapPreview), findsNothing);
      expect(find.byKey(const Key('show_on_map')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
