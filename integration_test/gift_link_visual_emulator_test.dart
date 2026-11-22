import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  testWidgets('capture link code flow in Light/Dark and RU/EN', (tester) async {
    await binding.convertFlutterSurfaceToImage();
    final output = Directory(
      '/data/user/0/com.gulsezim.memorydrop/files/gift_link_visuals',
    );
    await output.create(recursive: true);
    for (final theme in ['light', 'dark']) {
      for (final language in ['en', 'ru']) {
        SharedPreferences.setMockInitialValues({
          'language_code': language,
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
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pumpAndSettle();
          final filename = '${name}_${theme}_$language.png';
          await File('${output.path}/$filename')
              .writeAsBytes(await binding.takeScreenshot(filename));
          expect(tester.takeException(), isNull);
        }

        router.go('/drops');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MemoryDropApp(),
          ),
        );
        await capture('reference_my_drops');
        router.go('/gift-capsules/gift-1/share');
        await capture('share_methods');
        await tester.tap(find.byKey(const Key('gift_create_link')));
        await capture('share_code');
        final token = gifts.tokens.keys.single;
        await tester.tap(find.byKey(const Key('gift_copy_code')));
        await tester.pumpAndSettle();
        expect((await Clipboard.getData(Clipboard.kTextPlain))?.text, token);
        await tester.pump(const Duration(seconds: 5));
        final revoked = await gifts.createOneTimeInvitation(
          capsuleId: 'gift-1',
        );
        await gifts.revokeInvitation(
          capsuleId: 'gift-1',
          invitationId: revoked.invitationId,
        );
        final expired = await gifts.createOneTimeInvitation(
          capsuleId: 'gift-1',
          validity: const Duration(seconds: -1),
        );

        gifts.currentUid = 'user-b';
        auth.setUser('b@example.com', uid: 'user-b');
        router.go('/gift/enter');
        await capture('code_entry');
        await tester.enterText(find.byKey(const Key('gift_code_field')), token);
        await tester.tap(find.byKey(const Key('gift_lookup_code')));
        FocusManager.instance.primaryFocus?.unfocus();
        await capture('safe_preview');
        await tester.scrollUntilVisible(
          find.byKey(const Key('gift_claim')),
          80,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('gift_claim')));
        await capture('claim_confirmation');
        await tester.tap(find.byKey(const Key('gift_confirm_claim')));
        await capture('received_locked');
        await tester.pump(const Duration(seconds: 5));

        router.go('/gift/enter');
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('gift_code_field')),
          revoked.token,
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('gift_lookup_code')));
        await tester.pumpAndSettle();
        expect(
          find.text(
            language == 'ru'
                ? 'Приглашение отозвано.'
                : 'This invitation was revoked.',
          ),
          findsOneWidget,
        );
        await capture('revoked_code');
        router.go('/gift-capsules/inbox');
        await tester.pumpAndSettle();
        router.go('/gift/enter');
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('gift_code_field')),
          expired.token,
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('gift_lookup_code')));
        await tester.pumpAndSettle();
        expect(
          find.text(
            language == 'ru'
                ? 'Срок приглашения истёк.'
                : 'This invitation has expired.',
          ),
          findsOneWidget,
        );
        await capture('expired_code');

        gifts.currentUid = 'user-a';
        auth.setUser('a@example.com', uid: 'user-a');
        router.go('/gift-capsules/sent');
        await capture('sent_link');
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        auth.dispose();
      }
    }
  });
}
