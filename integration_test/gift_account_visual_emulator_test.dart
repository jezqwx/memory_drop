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

  testWidgets('capture account invitation flow in Light and Dark', (
    tester,
  ) async {
    await binding.convertFlutterSurfaceToImage();
    final output = Directory(
      '/data/user/0/com.gulsezim.memorydrop/files/gift_account_visuals',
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
        message: 'Hidden for the recipient',
        unlockAt: DateTime.now().toUtc().add(const Duration(days: 7)),
      );
      await gifts.sealCapsule('gift-1');
      gifts.profiles['alice'] = PublicProfile(
        uid: 'user-a',
        handle: 'alice',
        displayName: 'Alice',
        createdAt: DateTime.now().toUtc(),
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
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pumpAndSettle();
        await File('${output.path}/${name}_$theme.png')
            .writeAsBytes(await binding.takeScreenshot('${name}_$theme'));
      }

      router.go('/drops');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MemoryDropApp(),
        ),
      );
      await capture('reference_my_drops');
      container
          .read(selectedGiftRecipientProvider(('user-a', 'gift-1')).notifier)
          .select(gifts.profiles['bekzat']!);
      router.go('/gift-capsules/gift-1');
      await capture('send_ready');
      await tester.tap(find.byKey(const Key('gift_send_account')));
      await capture('send_confirmation');
      await tester.tap(find.byKey(const Key('gift_confirm_send')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      router.go('/gift-capsules/sent');
      await capture('sent_pending');

      gifts.currentUid = 'user-b';
      auth.setUser('b@example.com', uid: 'user-b');
      router.go('/gift-capsules/inbox');
      await capture('received_pending');
      router.go('/gift-capsules/inbox/gift-1_user-b');
      await capture('invitation_pending');
      await tester.tap(find.byKey(const Key('gift_accept')));
      await capture('received_locked');

      await tester.pump(const Duration(seconds: 5));

      gifts.currentUid = 'user-a';
      auth.setUser('a@example.com', uid: 'user-a');
      router.go('/gift-capsules/sent');
      await capture('sent_accepted');
      await tester.tap(find.byKey(const Key('gift_revoke_gift-1_user-b')));
      await capture('revoke_confirmation');
      await tester.tap(find.byKey(const Key('gift_confirm_revoke')));
      await capture('sent_revoked');
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      auth.dispose();
    }
  });
}
