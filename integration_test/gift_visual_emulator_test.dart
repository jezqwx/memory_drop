import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/config/gift_capsules_feature.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/providers/gift_capsule_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/support/fake_auth_service.dart';
import '../test/support/fake_gift_capsule_repository.dart';

class _EmptyDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [];
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture Gift Capsules on Android in both themes', (
    tester,
  ) async {
    await binding.convertFlutterSurfaceToImage();
    final output = Directory(
      '/data/user/0/com.gulsezim.memorydrop/files/gift_visuals',
    );
    await output.create(recursive: true);
    for (final theme in ['light', 'dark']) {
      SharedPreferences.setMockInitialValues({
        'language_code': 'en',
        'theme_mode': theme,
      });
      final auth = FakeAuthService(
        initialEmail: 'a@example.com',
        initialUid: 'user-a',
      );
      final gifts = FakeGiftCapsuleRepository();
      await gifts.createDraftWithContent(
        previewTitle: 'A letter for tomorrow',
        message: 'A private message',
        unlockAt: DateTime.now().toUtc().add(const Duration(days: 7)),
      );
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          giftCapsulesEnabledProvider.overrideWithValue(true),
          giftCapsuleRepositoryProvider.overrideWithValue(gifts),
          dropsProvider.overrideWith(_EmptyDropsNotifier.new),
        ],
      );
      final router = container.read(appRouterProvider);
      router.go('/gift-capsules/create');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await tester.pumpAndSettle();
      await File('${output.path}/create_$theme.png')
          .writeAsBytes(await binding.takeScreenshot('create_$theme'));
      await tester.ensureVisible(find.byKey(const Key('gift_seal')));
      await tester.pumpAndSettle();
      await File('${output.path}/create_bottom_$theme.png')
          .writeAsBytes(await binding.takeScreenshot('create_bottom_$theme'));
      router.go('/gift-capsules');
      await tester.pumpAndSettle();
      await File('${output.path}/list_$theme.png')
          .writeAsBytes(await binding.takeScreenshot('list_$theme'));
      router.go('/create');
      await tester.pumpAndSettle();
      await File('${output.path}/reference_create_drop_$theme.png')
          .writeAsBytes(
            await binding.takeScreenshot('reference_create_drop_$theme'),
          );
      router.go('/drops');
      await tester.pumpAndSettle();
      await File(
        '${output.path}/reference_my_drops_$theme.png',
      ).writeAsBytes(await binding.takeScreenshot('reference_my_drops_$theme'));
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      auth.dispose();
    }
  });
}
