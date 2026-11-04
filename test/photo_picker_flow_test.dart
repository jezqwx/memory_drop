import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/services/drop_photo_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_drop_cloud_data_source.dart';
import 'support/fake_drop_local_data_source.dart';

class _FakePhotoPicker implements DropPhotoPicker {
  _FakePhotoPicker(this.bytes);
  final Uint8List bytes;
  ImageSource? chosenSource;

  @override
  Future<Uint8List?> pick(ImageSource source) async {
    chosenSource = source;
    return bytes;
  }

  @override
  Future<Uint8List?> recoverLostPhoto() async => null;
}

void main() {
  testWidgets('Gallery photo is previewed and saved locally with a drop', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final bytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScL/nwAAAABJRU5ErkJggg==',
    );
    final picker = _FakePhotoPicker(bytes);
    final auth = FakeAuthService(
      initialEmail: 'photo@example.com',
      initialUid: 'photo-user',
    );
    final cloud = FakeDropCloudDataSource();
    final local = FakeDropLocalDataSource();
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        dropCloudDataSourceProvider.overrideWithValue(cloud),
        dropLocalDataSourceProvider.overrideWithValue(local),
        dropPhotoPickerProvider.overrideWithValue(picker),
      ],
    );
    addTearDown(() {
      container.dispose();
      auth.dispose();
    });
    final router = container.read(appRouterProvider);
    router.go('/');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MemoryDropApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create-navigation-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create_photo_placeholder')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.photo_library_outlined));
    await tester.pumpAndSettle();
    expect(picker.chosenSource, ImageSource.gallery);
    expect(find.byType(Image), findsWidgets);
    await tester.enterText(
      find.byKey(const Key('create_title')),
      'Photo moment',
    );
    await tester.enterText(find.byKey(const Key('create_location')), 'Almaty');
    await tester.enterText(find.byKey(const Key('create_message')), 'Hello');
    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('create_submit'));
    await tester.scrollUntilVisible(
      save,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/drops');
    expect(
      local.getCachedDrops('photo-user').single.toEntity().photoBytes,
      bytes,
    );
    expect(cloud.find('photo-user', 'drop-1')?.localPhotoBase64, isNull);
    await tester.tap(find.byKey(const Key('create-navigation-button')));
    await tester.pumpAndSettle();
    expect(find.text('Удалить фото'), findsNothing);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('create_title')))
          .controller!
          .text,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
  });
}
