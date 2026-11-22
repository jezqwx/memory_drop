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

  testWidgets(
    'capture locked, available and opened in both themes and languages',
    (tester) async {
      await binding.convertFlutterSurfaceToImage();
      final output = Directory(
        '/data/user/0/com.gulsezim.memorydrop/files/gift_opening_visuals',
      );
      await output.create(recursive: true);
      for (final theme in ['light', 'dark']) {
        for (final language in ['en', 'ru']) {
          SharedPreferences.setMockInitialValues({
            'language_code': language,
            'theme_mode': theme,
          });
          final auth = FakeAuthService(
            initialEmail: 'b@example.com',
            initialUid: 'user-b',
          );
          final gifts = FakeGiftCapsuleRepository();
          gifts.currentUid = 'user-a';
          final capsule = await gifts.createDraftWithContent(
            previewTitle: 'A letter for tomorrow',
            message: 'You made an ordinary day unforgettable.\nThank you.',
            unlockAt: DateTime.now().toUtc().add(const Duration(days: 1)),
          );
          await gifts.sealCapsule(capsule.id);
          await gifts.sendToAccount(
            capsuleId: capsule.id,
            recipientUid: 'user-b',
          );
          gifts.currentUid = 'user-b';
          await gifts.acceptInvitation(
            capsuleId: capsule.id,
            invitationId: 'gift-1_user-b',
          );
          var now = DateTime.now().toUtc();
          gifts.accessAllowed = false;
          final container = ProviderContainer(
            overrides: [
              authServiceProvider.overrideWithValue(auth),
              giftCapsulesEnabledProvider.overrideWithValue(true),
              giftCapsuleRepositoryProvider.overrideWithValue(gifts),
              giftClockProvider.overrideWithValue(() => now),
              dropsProvider.overrideWith(_EmptyDropsNotifier.new),
            ],
          );
          final router = container.read(appRouterProvider);

          Future<void> capture(String state) async {
            await tester.pump(const Duration(milliseconds: 700));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final name = '${state}_${theme}_$language.png';
            await File('${output.path}/$name')
                .writeAsBytes(await binding.takeScreenshot(name));
          }

          router.go('/gift-capsules/inbox/gift-1_user-b');
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const MemoryDropApp(),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('gift_countdown')), findsOneWidget);
          await capture('locked');

          now = capsule.unlockAt.add(const Duration(seconds: 1));
          gifts.accessAllowed = true;
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('gift_open_received')), findsOneWidget);
          await capture('available');

          await tester.ensureVisible(
            find.byKey(const Key('gift_open_received')),
          );
          await tester.tap(find.byKey(const Key('gift_open_received')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('gift_opened_message')), findsOneWidget);
          await capture('opened');

          await tester.pumpWidget(const SizedBox.shrink());
          container.dispose();
          auth.dispose();
        }
      }
    },
  );
}
