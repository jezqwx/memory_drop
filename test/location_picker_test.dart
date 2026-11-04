import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/data/models/memory_drop_model.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/screens/location_picker_screen.dart';
import 'package:memory_drop/presentation/services/location_service.dart';
import 'package:memory_drop/presentation/services/place_search_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_drop_cloud_data_source.dart';
import 'support/fake_drop_local_data_source.dart';

class _FakeLocationService implements LocationService {
  _FakeLocationService({this.point, this.failure});

  final LatLng? point;
  final LocationFailure? failure;

  @override
  Future<LatLng> getCurrentPosition() async {
    if (failure != null) throw LocationException(failure!);
    return point!;
  }
}

class _DelayedLocationService implements LocationService {
  final result = Completer<LatLng>();

  @override
  Future<LatLng> getCurrentPosition() => result.future;
}

class _FakePlaceSearchService implements PlaceSearchService {
  String? lastQuery;

  @override
  Future<List<PlaceSearchResult>> search(
    String query,
    String languageCode,
  ) async {
    lastQuery = query;
    return [
      const PlaceSearchResult(
        name: 'Medeu, Almaty',
        position: LatLng(43.157, 77.058),
      ),
    ];
  }
}

void main() {
  for (final searchSize in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('Place search selects result at $searchSize', (tester) async {
      await tester.binding.setSurfaceSize(searchSize);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final auth = FakeAuthService(initialEmail: 'map@example.com');
      final search = _FakePlaceSearchService();
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          locationServiceProvider.overrideWithValue(
            _FakeLocationService(failure: LocationFailure.denied),
          ),
          placeSearchServiceProvider.overrideWithValue(search),
          locationTileLayerProvider.overrideWithValue(const SizedBox.shrink()),
        ],
      );
      addTearDown(() {
        container.dispose();
        auth.dispose();
      });
      container.read(appRouterProvider).go('/location-picker');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('location_search')), 'Medeu');
      await tester.tap(find.byKey(const Key('search_place_button')));
      await tester.pumpAndSettle();
      expect(search.lastQuery, 'Medeu');
      await tester.tap(find.byKey(const Key('place_result_0')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<MarkerLayer>(find.byType(MarkerLayer))
            .markers
            .single
            .point,
        const LatLng(43.157, 77.058),
      );
      expect(find.text('Medeu, Almaty'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [
    const Size(390, 844),
    const Size(412, 915),
    const Size(768, 1024),
    const Size(1024, 768),
    const Size(844, 390),
  ]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('Picker fits ${size.width}x${size.height} ${mode.name}', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        SharedPreferences.setMockInitialValues({'theme_mode': mode.name});
        final auth = FakeAuthService(initialEmail: 'map@example.com');
        final container = ProviderContainer(
          overrides: [
            authServiceProvider.overrideWithValue(auth),
            locationServiceProvider.overrideWithValue(
              _FakeLocationService(failure: LocationFailure.serviceDisabled),
            ),
            locationTileLayerProvider.overrideWithValue(
              const SizedBox.shrink(),
            ),
          ],
        );
        addTearDown(() {
          container.dispose();
          auth.dispose();
        });
        final router = container.read(appRouterProvider);
        router.go('/location-picker');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MemoryDropApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(FlutterMap), findsOneWidget);
        expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
        expect(find.byKey(const Key('select_location')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('Old cached drops without coordinates remain readable', () {
    final model = MemoryDropModel.fromJson({
      'id': 'old',
      'title': 'Old memory',
      'location': 'Almaty',
      'locked': false,
    });
    expect(model.toEntity().latitude, isNull);
    expect(model.toEntity().longitude, isNull);
    expect(model.toJson()['latitude'], isNull);
  });

  testWidgets('Late GPS result does not replace a manually selected point', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthService(initialEmail: 'map@example.com');
    final location = _DelayedLocationService();
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        locationServiceProvider.overrideWithValue(location),
        locationTileLayerProvider.overrideWithValue(const SizedBox.shrink()),
      ],
    );
    addTearDown(() {
      container.dispose();
      auth.dispose();
    });
    final router = container.read(appRouterProvider);
    router.go('/location-picker');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pump();
    await tester.pump();
    tester.widget<FlutterMap>(find.byType(FlutterMap)).options.onTap!(
      const TapPosition(Offset.zero, Offset.zero),
      const LatLng(43.26, 76.91),
    );
    await tester.pump();
    location.result.complete(const LatLng(37.42, -122.08));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.single.point,
      const LatLng(43.26, 76.91),
    );
  });

  testWidgets('GPS point and map tap return coordinates to Create Drop', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthService(
      initialEmail: 'map@example.com',
      initialUid: 'map-user',
    );
    final cloud = FakeDropCloudDataSource();
    final local = FakeDropLocalDataSource();
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        dropCloudDataSourceProvider.overrideWithValue(cloud),
        dropLocalDataSourceProvider.overrideWithValue(local),
        locationServiceProvider.overrideWithValue(
          _FakeLocationService(point: const LatLng(43.25, 76.9)),
        ),
        locationTileLayerProvider.overrideWithValue(const SizedBox.shrink()),
      ],
    );
    addTearDown(() {
      container.dispose();
      auth.dispose();
    });
    final router = container.read(appRouterProvider);
    router.go('/create');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Выбрать место'));
    await tester.pumpAndSettle();
    expect(find.byType(LocationPickerScreen), findsOneWidget);
    expect(
      tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.single.point,
      const LatLng(43.25, 76.9),
    );

    tester.widget<FlutterMap>(find.byType(FlutterMap)).options.onTap!(
      const TapPosition(Offset.zero, Offset.zero),
      const LatLng(43.26, 76.91),
    );
    await tester.pumpAndSettle();
    final selected = tester
        .widget<MarkerLayer>(find.byType(MarkerLayer))
        .markers
        .single
        .point;
    expect(selected, isNot(const LatLng(43.25, 76.9)));

    await tester.tap(find.byKey(const Key('select_location')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/create');
    expect(
      find.textContaining(selected.latitude.toStringAsFixed(5)),
      findsWidgets,
    );

    await tester.enterText(
      find.byKey(const Key('create_title')),
      'Mapped memory',
    );
    await tester.enterText(
      find.byKey(const Key('create_message')),
      'At this place',
    );
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, 'Сохранить воспоминание'),
    );
    await tester.pumpAndSettle();
    expect(
      cloud.find('map-user', 'drop-1')?.latitude,
      closeTo(selected.latitude, 0.000001),
    );
    expect(
      cloud.find('map-user', 'drop-1')?.longitude,
      closeTo(selected.longitude, 0.000001),
    );
    expect(
      local.getCachedDrops('map-user').single.latitude,
      closeTo(selected.latitude, 0.000001),
    );
  });

  testWidgets('Denied location leaves the map usable with Almaty fallback', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthService(initialEmail: 'map@example.com');
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        dropCloudDataSourceProvider.overrideWithValue(
          FakeDropCloudDataSource(),
        ),
        dropLocalDataSourceProvider.overrideWithValue(
          FakeDropLocalDataSource(),
        ),
        locationServiceProvider.overrideWithValue(
          _FakeLocationService(failure: LocationFailure.denied),
        ),
        locationTileLayerProvider.overrideWithValue(const SizedBox.shrink()),
      ],
    );
    addTearDown(() {
      container.dispose();
      auth.dispose();
    });
    final router = container.read(appRouterProvider);
    router.go('/location-picker');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Доступ к геолокации отклонён'), findsOneWidget);
    expect(
      tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers.single.point,
      const LatLng(43.238949, 76.889709),
    );
    expect(find.byKey(const Key('select_location')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
