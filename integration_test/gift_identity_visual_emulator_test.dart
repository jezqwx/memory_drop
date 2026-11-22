import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/config/gift_capsules_feature.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/gift_capsule.dart';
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

  testWidgets('capture public ID and recipient flow in both themes', (
    tester,
  ) async {
    await binding.convertFlutterSurfaceToImage();
    final output = Directory(
      '/data/user/0/com.gulsezim.memorydrop/files/gift_identity_visuals',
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
        message: 'Private',
        unlockAt: DateTime.now().toUtc().add(const Duration(days: 7)),
      );
      gifts.profiles['bekzat'] = PublicProfile(
        uid: 'user-b',
        handle: 'bekzat',
        displayName: 'Bekzat',
        createdAt: DateTime.now().toUtc(),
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
      Future<void> capture(String name) async {
        await tester.pumpAndSettle();
        await File('${output.path}/${name}_$theme.png')
            .writeAsBytes(await binding.takeScreenshot('${name}_$theme'));
      }

      router.go('/profile/memory-drop-id');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await capture('setup');
      router.go('/profile');
      await capture('reference_profile');
      router.go('/gift-capsules/gift-1');
      await capture('reference_details');
      await tester.tap(find.byKey(const Key('gift_choose_recipient')));
      await capture('search_empty');
      await tester.enterText(
        find.byKey(const Key('gift_recipient_query')),
        '@bekzat',
      );
      await tester.tap(find.byKey(const Key('gift_recipient_search')));
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 800));
      await capture('search_result');
      await tester.tap(find.byKey(const Key('gift_recipient_select')));
      await capture('recipient_selected');
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      auth.dispose();
    }
  });
}
