import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_drop/app.dart';
import 'package:memory_drop/core/config/gift_capsules_feature.dart';
import 'package:memory_drop/core/config/gift_https_links.dart';
import 'package:memory_drop/core/router/app_router.dart';
import 'package:memory_drop/domain/entities/gift_capsule.dart';
import 'package:memory_drop/domain/entities/gift_failure.dart';
import 'package:memory_drop/domain/entities/memory_drop.dart';
import 'package:memory_drop/presentation/providers/auth_provider.dart';
import 'package:memory_drop/presentation/providers/drop_providers.dart';
import 'package:memory_drop/presentation/providers/gift_capsule_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_service.dart';
import 'support/fake_gift_capsule_repository.dart';

class _EmptyDropsNotifier extends DropsNotifier {
  @override
  Future<List<MemoryDrop>> build() async => const [];
}

Future<
  (ProviderContainer, GoRouter, FakeAuthService, FakeGiftCapsuleRepository)
>
_pump(
  WidgetTester tester, {
  String route = '/gift-capsules/gift-1',
  String language = 'en',
  String theme = 'light',
  Size size = const Size(390, 844),
  DateTime Function()? clock,
  GiftHttpsLinks? links,
  bool hideHttpsLinks = false,
  bool startFromClaimLink = false,
  bool platformInitialClaim = false,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({
    'language_code': language,
    'theme_mode': theme,
  });
  final auth = FakeAuthService(
    initialEmail: 'a@example.com',
    initialUid: 'user-a',
  );
  final gifts = FakeGiftCapsuleRepository();
  gifts.profiles['alice'] = PublicProfile(
    uid: 'user-a',
    handle: 'alice',
    displayName: 'Alice',
    createdAt: DateTime.now().toUtc(),
  );
  gifts.profiles['bob'] = PublicProfile(
    uid: 'user-b',
    handle: 'bob',
    displayName: 'Bob',
    createdAt: DateTime.now().toUtc(),
  );
  await gifts.createDraftWithContent(
    previewTitle: 'Shared evening',
    message: 'SECRET MESSAGE',
    unlockAt: DateTime.now().toUtc().add(const Duration(days: 1)),
  );
  await gifts.sealCapsule('gift-1');
  var startRoute = route;
  if (startFromClaimLink) {
    final created = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    startRoute = '/gift/claim/${created.token}';
    if (platformInitialClaim) {
      tester.binding.platformDispatcher.defaultRouteNameTestValue =
          GiftHttpsLinks(giftHostingHost).forToken(created.token).toString();
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
    }
  }
  final container = ProviderContainer(
    overrides: [
      authServiceProvider.overrideWithValue(auth),
      giftCapsulesEnabledProvider.overrideWithValue(true),
      giftCapsuleRepositoryProvider.overrideWithValue(gifts),
      giftClockProvider.overrideWithValue(clock ?? DateTime.now),
      if (hideHttpsLinks)
        verifiedGiftHttpsLinksProvider.overrideWithValue(null)
      else if (links != null)
        verifiedGiftHttpsLinksProvider.overrideWithValue(links),
      dropsProvider.overrideWith(_EmptyDropsNotifier.new),
    ],
  );
  addTearDown(() {
    container.dispose();
    auth.dispose();
  });
  final router = container.read(appRouterProvider);
  if (!platformInitialClaim) router.go(startRoute);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MemoryDropApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (container, router, auth, gifts);
}

void main() {
  testWidgets('owner confirms send and duplicate press cannot create invite', (
    tester,
  ) async {
    final (container, _, _, gifts) = await _pump(tester);
    container
        .read(selectedGiftRecipientProvider(('user-a', 'gift-1')).notifier)
        .select(gifts.profiles['bob']!);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_send_account')));
    await tester.pumpAndSettle();
    expect(gifts.invitations, isEmpty);
    await tester.tap(find.byKey(const Key('gift_confirm_send')));
    await tester.pumpAndSettle();
    expect(gifts.invitations.length, 1);
    expect(
      gifts.invitations.values.single.status,
      GiftInvitationStatus.pending,
    );
    expect(find.byKey(const Key('gift_send_account')), findsNothing);
    expect(find.text('Waiting for acceptance'), findsOneWidget);
    expect(gifts.invitations.length, 1);
  });

  testWidgets(
    'recipient sees safe preview, accepts, stays locked; owner revokes',
    (tester) async {
      final (_, router, auth, gifts) = await _pump(tester);
      await gifts.sendToAccount(capsuleId: 'gift-1', recipientUid: 'user-b');
      gifts.currentUid = 'user-b';
      auth.setUser('b@example.com', uid: 'user-b');
      router.go('/gift-capsules/inbox');
      await tester.pumpAndSettle();
      expect(find.text('Shared evening'), findsOneWidget);
      expect(find.text('SECRET MESSAGE'), findsNothing);
      await tester.tap(find.byKey(const Key('gift_inbox_gift-1_user-b')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('gift_accept')), findsOneWidget);
      expect(find.text('SECRET MESSAGE'), findsNothing);
      await tester.tap(find.byKey(const Key('gift_accept')));
      await tester.pumpAndSettle();
      expect(
        gifts.invitations.values.single.status,
        GiftInvitationStatus.accepted,
      );
      expect(find.text('Locked until the opening date'), findsOneWidget);
      expect(find.text('SECRET MESSAGE'), findsNothing);
      gifts.currentUid = 'user-a';
      auth.setUser('a@example.com', uid: 'user-a');
      router.go('/gift-capsules/sent');
      await tester.pumpAndSettle();
      expect(find.text('Accepted'), findsOneWidget);
      await tester.tap(find.byKey(const Key('gift_revoke_gift-1_user-b')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('gift_confirm_revoke')));
      await tester.pumpAndSettle();
      expect(
        gifts.invitations.values.single.status,
        GiftInvitationStatus.revoked,
      );
      expect(find.text('Revoked'), findsOneWidget);
    },
  );

  testWidgets('recipient can decline without opening content', (tester) async {
    final (_, router, auth, gifts) = await _pump(tester);
    await gifts.sendToAccount(capsuleId: 'gift-1', recipientUid: 'user-b');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    router.go('/gift-capsules/inbox/gift-1_user-b');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_decline')));
    await tester.pumpAndSettle();
    expect(
      gifts.invitations.values.single.status,
      GiftInvitationStatus.declined,
    );
    expect(find.text('SECRET MESSAGE'), findsNothing);
  });

  testWidgets('link code preview and confirmed claim reach Received', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(
      tester,
      route: '/gift-capsules/gift-1/share',
    );
    expect(find.byKey(const Key('gift_share_account')), findsOneWidget);
    await tester.tap(find.byKey(const Key('gift_create_link')));
    await tester.pumpAndSettle();
    expect(gifts.tokenCreateCalls, 1);
    expect(find.byKey(const Key('gift_copy_code')), findsOneWidget);
    final token = gifts.tokens.keys.single;
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    router.go('/gift/enter');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('gift_code_field')), token);
    await tester.tap(find.byKey(const Key('gift_lookup_code')));
    await tester.pumpAndSettle();
    expect(find.text('Shared evening'), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsNothing);
    await tester.tap(find.byKey(const Key('gift_claim')));
    await tester.pumpAndSettle();
    expect(gifts.tokens[token]!.state, InviteTokenState.unused);
    await tester.tap(find.byKey(const Key('gift_confirm_claim')));
    await tester.pumpAndSettle();
    expect(gifts.tokens[token]!.state, InviteTokenState.claimed);
    expect(
      gifts.invitations.values.single.status,
      GiftInvitationStatus.accepted,
    );
    expect(find.text('Locked until the opening date'), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsNothing);
  });

  testWidgets('share action sends the real code to Android share channel', (
    tester,
  ) async {
    const channel = MethodChannel('memory_drop/share');
    MethodCall? invoked;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      invoked = call;
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final (_, _, _, gifts) = await _pump(
      tester,
      route: '/gift-capsules/gift-1/share',
      hideHttpsLinks: true,
    );
    await tester.tap(find.byKey(const Key('gift_create_link')));
    await tester.pumpAndSettle();
    final token = gifts.tokens.keys.single;
    await tester.tap(find.byKey(const Key('gift_share_code')));
    await tester.pumpAndSettle();
    expect(invoked?.method, 'shareText');
    expect((invoked?.arguments as Map)['text'], contains(token));
    expect((invoked?.arguments as Map)['text'], isNot(contains('https://')));
  });

  testWidgets('verified-host UI copies and shares the exact HTTPS link', (
    tester,
  ) async {
    const channel = MethodChannel('memory_drop/share');
    MethodCall? invoked;
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      invoked = call;
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final (_, _, _, gifts) = await _pump(
      tester,
      route: '/gift-capsules/gift-1/share',
    );
    expect(find.byKey(const Key('gift_copy_link')), findsNothing);
    await tester.tap(find.byKey(const Key('gift_create_link')));
    await tester.pumpAndSettle();
    final token = gifts.tokens.keys.single;
    final link = 'https://memorydrop-abc69.web.app/gift/claim/$token';
    await tester.ensureVisible(find.byKey(const Key('gift_copy_link')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_copy_link')));
    await tester.pumpAndSettle();
    expect(copied, link);
    await tester.ensureVisible(find.byKey(const Key('gift_share_link')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_share_link')));
    await tester.pumpAndSettle();
    expect(invoked?.method, 'shareText');
    expect((invoked?.arguments as Map)['text'], link);
    expect(find.byKey(const Key('gift_copy_code')), findsOneWidget);
    expect(find.byKey(const Key('gift_share_code')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('gift_copy_code')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_copy_code')));
    await tester.pumpAndSettle();
    expect(copied, token);
  });

  for (final theme in ['light', 'dark']) {
    for (final language in ['en', 'ru']) {
      for (final size in [const Size(390, 844), const Size(844, 390)]) {
        testWidgets('verified link fits $theme $language $size', (
          tester,
        ) async {
          final (_, _, _, gifts) = await _pump(
            tester,
            route: '/gift-capsules/gift-1/share',
            theme: theme,
            language: language,
            size: size,
          );
          await tester.ensureVisible(find.byKey(const Key('gift_create_link')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('gift_create_link')));
          await tester.pumpAndSettle();
          expect(gifts.tokens, hasLength(1));
          expect(find.byKey(const Key('gift_copy_link')), findsOneWidget);
          expect(find.byKey(const Key('gift_share_link')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('revoked and expired codes show safe errors', (tester) async {
    final (_, router, auth, gifts) = await _pump(tester);
    final revoked = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    await gifts.revokeInvitation(
      capsuleId: 'gift-1',
      invitationId: revoked.invitationId,
    );
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    router.go('/gift/enter');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('gift_code_field')),
      revoked.token,
    );
    await tester.tap(find.byKey(const Key('gift_lookup_code')));
    await tester.pumpAndSettle();
    expect(find.text('This invitation was revoked.'), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsNothing);
  });

  testWidgets(
    'changing a revoked code to an expired code refreshes the error',
    (tester) async {
      final (_, router, auth, gifts) = await _pump(tester);
      final revoked = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
      await gifts.revokeInvitation(
        capsuleId: 'gift-1',
        invitationId: revoked.invitationId,
      );
      final expired = await gifts.createOneTimeInvitation(
        capsuleId: 'gift-1',
        validity: const Duration(seconds: -1),
      );
      expect(expired.token, isNot(revoked.token));
      gifts.currentUid = 'user-b';
      auth.setUser('b@example.com', uid: 'user-b');
      router.go('/gift/enter');
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('gift_code_field')),
        revoked.token,
      );
      await tester.tap(find.byKey(const Key('gift_lookup_code')));
      await tester.pumpAndSettle();
      expect(find.text('This invitation was revoked.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('gift_code_field')),
        expired.token,
      );
      await tester.tap(find.byKey(const Key('gift_lookup_code')));
      await tester.pumpAndSettle();
      expect(find.text('This invitation has expired.'), findsOneWidget);
    },
  );

  testWidgets('claim route survives login and clears on account change', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(tester);
    final created = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    auth.setUser(null);
    router.go('/gift/claim/${created.token}');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift/claim/${created.token}',
    );
    expect(find.text('Shared evening'), findsOneWidget);
    auth.setUser(null);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    gifts.currentUid = 'user-a';
    auth.setUser('a@example.com', uid: 'user-a');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/profile');
  });

  testWidgets('registration returns to the pending claim preview', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(tester);
    final created = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    auth.setUser(null);
    router.go('/gift/claim/${created.token}');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    router.go('/register');
    await tester.pumpAndSettle();
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift/claim/${created.token}',
    );
    expect(find.text('Shared evening'), findsOneWidget);
    expect(gifts.tokens[created.token]!.state, InviteTokenState.unused);
  });

  testWidgets('claim path at app start shows preview without claiming', (
    tester,
  ) async {
    final (_, router, _, gifts) = await _pump(tester, startFromClaimLink: true);
    final token = gifts.tokens.keys.single;
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift/claim/$token',
    );
    expect(find.text('Shared evening'), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsNothing);
    expect(gifts.tokens[token]!.state, InviteTokenState.unused);
  });

  testWidgets('platform cold HTTPS route opens preview without claiming', (
    tester,
  ) async {
    final (_, router, _, gifts) = await _pump(
      tester,
      startFromClaimLink: true,
      platformInitialClaim: true,
    );
    final token = gifts.tokens.keys.single;
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift/claim/$token',
    );
    expect(find.text('Shared evening'), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsNothing);
    expect(gifts.tokens[token]!.state, InviteTokenState.unused);
  });

  testWidgets('platform warm HTTPS route opens preview for signed-in user', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(tester);
    final created = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await tester.pumpAndSettle();
    final link = GiftHttpsLinks(giftHostingHost).forToken(created.token);
    expect(await tester.binding.handlePushRoute(link.toString()), isTrue);
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift/claim/${created.token}',
    );
    expect(find.text('Shared evening'), findsOneWidget);
    expect(gifts.tokens[created.token]!.state, InviteTokenState.unused);
  });

  testWidgets('platform HTTPS route returns from login to preview', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(tester);
    final created = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    auth.setUser(null);
    await tester.pumpAndSettle();
    final link = GiftHttpsLinks(giftHostingHost).forToken(created.token);
    expect(await tester.binding.handlePushRoute(link.toString()), isTrue);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift/claim/${created.token}',
    );
    expect(find.text('Shared evening'), findsOneWidget);
    expect(gifts.tokens[created.token]!.state, InviteTokenState.unused);
  });

  testWidgets('warm claim path after logout returns from login', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(tester);
    final created = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    router.go('/gift/claim/${created.token}');
    await tester.pumpAndSettle();
    expect(find.text('Shared evening'), findsOneWidget);
    auth.setUser(null);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    router.go('/gift/claim/${created.token}');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    auth.setUser('b@example.com', uid: 'user-b');
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/gift/claim/${created.token}',
    );
    expect(gifts.tokens[created.token]!.state, InviteTokenState.unused);
  });

  testWidgets('offline token lookup shows retry without a raw exception', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(tester);
    final created = await gifts.createOneTimeInvitation(capsuleId: 'gift-1');
    gifts.tokenPreviewFailure = const NetworkUnavailable();
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    router.go('/gift/enter');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('gift_code_field')),
      created.token,
    );
    await tester.tap(find.byKey(const Key('gift_lookup_code')));
    await tester.pumpAndSettle();
    expect(
      find.text('No connection. Connect to the internet and try again.'),
      findsOneWidget,
    );
    gifts.tokenPreviewFailure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_claim')), findsOneWidget);
  });

  testWidgets('countdown checks access at zero, then opens on server read', (
    tester,
  ) async {
    var now = DateTime.now().toUtc();
    final (_, router, auth, gifts) = await _pump(tester, clock: () => now);
    await gifts.sendToAccount(capsuleId: 'gift-1', recipientUid: 'user-b');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await gifts.acceptInvitation(
      capsuleId: 'gift-1',
      invitationId: 'gift-1_user-b',
    );
    gifts.accessAllowed = false;
    router.go('/gift-capsules/inbox/gift-1_user-b');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_countdown')), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsNothing);
    expect(gifts.contentReads, 0);
    final checksBeforeDue = gifts.accessChecks;

    now = gifts.capsules['gift-1']!.unlockAt.add(const Duration(seconds: 1));
    gifts.accessFailure = const NetworkUnavailable();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(gifts.accessChecks, greaterThan(checksBeforeDue));
    expect(find.byKey(const Key('gift_open_received')), findsNothing);
    expect(find.text('SECRET MESSAGE'), findsNothing);
    expect(find.byKey(const Key('gift_retry_opening')), findsOneWidget);
    gifts.accessFailure = null;
    await tester.tap(find.byKey(const Key('gift_retry_opening')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_open_received')), findsNothing);
    gifts.accessAllowed = true;
    await tester.tap(find.byKey(const Key('gift_retry_opening')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_open_received')), findsOneWidget);
    expect(gifts.contentReads, 0);
    await tester.tap(find.byKey(const Key('gift_open_received')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_opened_message')), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsOneWidget);
    expect(gifts.contentReads, 1);

    gifts.accessFailure = const NetworkUnavailable();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('SECRET MESSAGE'), findsNothing);
    expect(find.byKey(const Key('gift_retry_opening')), findsOneWidget);
    gifts.accessFailure = null;
    await tester.tap(find.byKey(const Key('gift_retry_opening')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_open_received')), findsOneWidget);
    expect(find.text('SECRET MESSAGE'), findsNothing);
  });

  testWidgets('account change clears opened message and revoked access fails', (
    tester,
  ) async {
    final now = DateTime.now().toUtc().add(const Duration(days: 2));
    final (_, router, auth, gifts) = await _pump(tester, clock: () => now);
    await gifts.sendToAccount(capsuleId: 'gift-1', recipientUid: 'user-b');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await gifts.acceptInvitation(
      capsuleId: 'gift-1',
      invitationId: 'gift-1_user-b',
    );
    gifts.accessAllowed = true;
    router.go('/gift-capsules/inbox/gift-1_user-b');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gift_open_received')));
    await tester.pumpAndSettle();
    expect(find.text('SECRET MESSAGE'), findsOneWidget);

    gifts.currentUid = 'user-a';
    auth.setUser('a@example.com', uid: 'user-a');
    await tester.pumpAndSettle();
    expect(find.text('SECRET MESSAGE'), findsNothing);
    await gifts.revokeInvitation(
      capsuleId: 'gift-1',
      invitationId: 'gift-1_user-b',
    );
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    router.go('/gift-capsules/inbox/gift-1_user-b');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_open_received')), findsNothing);
    expect(find.text('SECRET MESSAGE'), findsNothing);
  });

  testWidgets('opened memory shows its image in a fullscreen viewer', (
    tester,
  ) async {
    final now = DateTime.now().toUtc().add(const Duration(days: 2));
    final (_, router, auth, gifts) = await _pump(tester, clock: () => now);
    gifts.photoPaths['gift-1'] = 'assets/images/welcome_light.png';
    await gifts.sendToAccount(capsuleId: 'gift-1', recipientUid: 'user-b');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await gifts.acceptInvitation(
      capsuleId: 'gift-1',
      invitationId: 'gift-1_user-b',
    );
    gifts.accessAllowed = true;
    router.go('/gift-capsules/inbox/gift-1_user-b');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('gift_open_received')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_opened_memory_card')), findsOneWidget);
    expect(find.byKey(const Key('gift_opened_image')), findsOneWidget);

    await tester.tap(find.byKey(const Key('gift_opened_image')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('gift_fullscreen_image_close')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('gift_fullscreen_image_close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('gift_opened_memory_card')), findsOneWidget);
  });

  testWidgets('resume queues one fresh access check while a check is running', (
    tester,
  ) async {
    final (_, router, auth, gifts) = await _pump(tester);
    await gifts.sendToAccount(capsuleId: 'gift-1', recipientUid: 'user-b');
    gifts.currentUid = 'user-b';
    auth.setUser('b@example.com', uid: 'user-b');
    await gifts.acceptInvitation(
      capsuleId: 'gift-1',
      invitationId: 'gift-1_user-b',
    );
    final gate = Completer<void>();
    gifts.accessGate = gate;
    router.go('/gift-capsules/inbox/gift-1_user-b');
    await tester.pump();
    await tester.pump();
    expect(gifts.accessChecks, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(gifts.accessChecks, 1);
    gate.complete();
    await tester.pumpAndSettle();
    expect(gifts.accessChecks, 2);
    expect(find.byKey(const Key('gift_countdown')), findsOneWidget);
  });

  for (final theme in ['light', 'dark']) {
    for (final language in ['en', 'ru']) {
      for (final size in [
        const Size(390, 844),
        const Size(412, 915),
        const Size(768, 1024),
        const Size(1024, 768),
        const Size(844, 390),
      ]) {
        testWidgets('opened long memory fits $theme $language $size', (
          tester,
        ) async {
          final now = DateTime.now().toUtc().add(const Duration(days: 2));
          final (_, router, auth, gifts) = await _pump(
            tester,
            clock: () => now,
            theme: theme,
            language: language,
            size: size,
          );
          gifts.messages['gift-1'] = List.filled(
            12,
            'A long memory with multiple lines.\nAnd a second line.',
          ).join('\n');
          await gifts.sendToAccount(
            capsuleId: 'gift-1',
            recipientUid: 'user-b',
          );
          gifts.currentUid = 'user-b';
          auth.setUser('b@example.com', uid: 'user-b');
          await gifts.acceptInvitation(
            capsuleId: 'gift-1',
            invitationId: 'gift-1_user-b',
          );
          gifts.accessAllowed = true;
          router.go('/gift-capsules/inbox/gift-1_user-b');
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.byKey(const Key('gift_open_received')),
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('gift_open_received')));
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('gift_opened_message')), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final theme in ['light', 'dark']) {
    for (final language in ['en', 'ru']) {
      for (final size in [
        const Size(390, 844),
        const Size(412, 915),
        const Size(768, 1024),
        const Size(1024, 768),
        const Size(844, 390),
      ]) {
        testWidgets('share and claim fit $theme $language $size', (
          tester,
        ) async {
          final (_, router, auth, gifts) = await _pump(
            tester,
            route: '/gift-capsules/gift-1/share',
            theme: theme,
            language: language,
            size: size,
          );
          expect(tester.takeException(), isNull);
          final token = await gifts.createOneTimeInvitation(
            capsuleId: 'gift-1',
          );
          gifts.currentUid = 'user-b';
          auth.setUser('b@example.com', uid: 'user-b');
          router.go('/gift/enter');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.enterText(
            find.byKey(const Key('gift_code_field')),
            token.token,
          );
          await tester.tap(find.byKey(const Key('gift_lookup_code')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final theme in ['light', 'dark']) {
    for (final language in ['en', 'ru']) {
      for (final size in [
        const Size(390, 844),
        const Size(412, 915),
        const Size(768, 1024),
        const Size(1024, 768),
        const Size(844, 390),
      ]) {
        testWidgets('inbox, invitation and sent fit $theme $language $size', (
          tester,
        ) async {
          final (_, router, auth, gifts) = await _pump(
            tester,
            theme: theme,
            language: language,
            size: size,
          );
          await gifts.sendToAccount(
            capsuleId: 'gift-1',
            recipientUid: 'user-b',
          );
          gifts.currentUid = 'user-b';
          auth.setUser('b@example.com', uid: 'user-b');
          router.go('/gift-capsules/inbox');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          router.go('/gift-capsules/inbox/gift-1_user-b');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          gifts.currentUid = 'user-a';
          auth.setUser('a@example.com', uid: 'user-a');
          router.go('/gift-capsules/sent');
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
