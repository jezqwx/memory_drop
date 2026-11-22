import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:memory_drop/core/config/gift_emulator_config.dart';
import 'package:memory_drop/core/config/gift_https_links.dart';
import 'package:memory_drop/data/datasources/gift_capsule_firestore_data_source.dart';
import 'package:memory_drop/data/datasources/gift_firestore_paths.dart';
import 'package:memory_drop/data/datasources/gift_identity_firestore_data_source.dart';
import 'package:memory_drop/data/datasources/gift_invitation_firestore_data_source.dart';
import 'package:memory_drop/data/datasources/gift_invite_token_generator.dart';
import 'package:memory_drop/data/datasources/gift_token_firestore_data_source.dart';
import 'package:memory_drop/data/repositories/gift_capsule_repository_impl.dart';
import 'package:memory_drop/domain/entities/gift_capsule.dart';
import 'package:memory_drop/domain/entities/gift_failure.dart';

Future<(FirebaseApp, FirebaseAuth, GiftCapsuleRepositoryImpl)> _account(
  String name,
  String email,
) async {
  final app = await Firebase.initializeApp(
    name: name,
    options: GiftEmulatorConfig.options,
  );
  final auth = FirebaseAuth.instanceFor(app: app);
  final firestore = FirebaseFirestore.instanceFor(app: app);
  await auth.useAuthEmulator(
    GiftEmulatorConfig.host,
    GiftEmulatorConfig.authPort,
    automaticHostMapping: false,
  );
  firestore.useFirestoreEmulator(
    GiftEmulatorConfig.host,
    GiftEmulatorConfig.firestorePort,
    automaticHostMapping: false,
  );
  firestore.settings = const Settings(persistenceEnabled: false);
  await auth.createUserWithEmailAndPassword(
    email: email,
    password: 'TestPassword123!',
  );
  final paths = GiftFirestorePaths(firestore);
  return (
    app,
    auth,
    GiftCapsuleRepositoryImpl(
      auth: auth,
      capsules: GiftCapsuleFirestoreDataSource(paths),
      invitations: GiftInvitationFirestoreDataSource(paths),
      identity: GiftIdentityFirestoreDataSource(paths),
      tokens: GiftTokenFirestoreDataSource(
        paths,
        const GiftInviteTokenGenerator(),
      ),
    ),
  );
}

Future<String> _sealed(
  GiftCapsuleRepositoryImpl repository,
  String title, {
  DateTime? unlockAt,
}) async {
  final draft = await repository.createDraftWithContent(
    previewTitle: title,
    message: 'Only the recipient may read this',
    unlockAt: unlockAt ?? DateTime.now().toUtc().add(const Duration(days: 1)),
  );
  await repository.sealCapsule(draft.id);
  return draft.id;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('link code preview, one-time claim, acceptance and revocation', (
    tester,
  ) async {
    final suffix = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final a = await _account('link-a-$suffix', 'a-$suffix@example.test');
    final b = await _account('link-b-$suffix', 'b-$suffix@example.test');
    final c = await _account('link-c-$suffix', 'c-$suffix@example.test');
    try {
      final ownerUid = a.$2.currentUser!.uid;
      final recipientUid = b.$2.currentUser!.uid;
      expect({ownerUid, recipientUid, c.$2.currentUser!.uid}.length, 3);
      await a.$3.createPublicProfile(handle: 'a_$suffix', displayName: 'A');
      await b.$3.createPublicProfile(handle: 'b_$suffix', displayName: 'B');

      final capsuleId = await _sealed(a.$3, 'Shared by code');
      final created = await a.$3.createOneTimeInvitation(capsuleId: capsuleId);
      expect(created.token, matches(RegExp(r'^[A-Za-z0-9_-]{32}$')));
      final link = GiftHttpsLinks(giftHostingHost).forToken(created.token);
      expect(link.scheme, 'https');
      expect(link.host, giftHostingHost);
      expect(link.pathSegments, ['gift', 'claim', created.token]);
      final preview = await b.$3.getTokenPreview(created.token);
      expect(preview.previewTitle, 'Shared by code');
      expect(preview.ownerUid, ownerUid);
      expect(preview.state, InviteTokenState.unused);
      await expectLater(
        a.$3.getTokenPreview(created.token),
        throwsA(isA<PermissionDenied>()),
      );
      await expectLater(
        b.$3.getContent(capsuleId),
        throwsA(isA<PermissionDenied>()),
      );
      final invitation = await b.$3.claimToken(created.token);
      expect(invitation.status, GiftInvitationStatus.pending);
      expect(invitation.recipientUid, recipientUid);
      final inbox = await b.$3.getIncomingInvitations();
      expect(inbox.single.previewTitle, 'Shared by code');
      expect(inbox.single.invitation.id, invitation.id);
      await expectLater(
        c.$3.claimToken(created.token),
        throwsA(isA<AlreadyClaimed>()),
      );
      await expectLater(
        b.$3.claimToken(created.token),
        throwsA(isA<AlreadyClaimed>()),
      );
      await b.$3.acceptInvitation(
        capsuleId: capsuleId,
        invitationId: invitation.id,
      );
      expect((await b.$3.getCapsule(capsuleId)).id, capsuleId);
      await expectLater(
        b.$3.getContent(capsuleId),
        throwsA(isA<CapsuleLocked>()),
      );
      await expectLater(
        c.$3.getContent(capsuleId),
        throwsA(isA<PermissionDenied>()),
      );
      await a.$3.revokeInvitation(
        capsuleId: capsuleId,
        invitationId: invitation.id,
      );
      expect(
        (await b.$3.getIncomingInvitations()).single.invitation.status,
        GiftInvitationStatus.revoked,
      );
      await expectLater(
        b.$3.getCapsule(capsuleId),
        throwsA(isA<PermissionDenied>()),
      );

      final reissued = await a.$3.createOneTimeInvitation(capsuleId: capsuleId);
      expect(reissued.token, isNot(created.token));
      final newInvite = await b.$3.claimToken(reissued.token);
      await b.$3.acceptInvitation(
        capsuleId: capsuleId,
        invitationId: newInvite.id,
      );
      expect(
        (await a.$3.getInvitation(capsuleId, newInvite.id)).status,
        GiftInvitationStatus.accepted,
      );
      expect((await b.$3.getCapsule(capsuleId)).id, capsuleId);

      final revokedId = await _sealed(a.$3, 'Revoked code');
      final revoked = await a.$3.createOneTimeInvitation(capsuleId: revokedId);
      await a.$3.revokeInvitation(
        capsuleId: revokedId,
        invitationId: revoked.invitationId,
      );
      await expectLater(
        b.$3.getTokenPreview(revoked.token),
        throwsA(isA<InvitationRevoked>()),
      );
      await expectLater(
        b.$3.claimToken(revoked.token),
        throwsA(isA<InvitationRevoked>()),
      );

      final expiredId = await _sealed(a.$3, 'Expired code');
      final expired = await a.$3.createOneTimeInvitation(
        capsuleId: expiredId,
        validity: const Duration(seconds: 3),
      );
      await Future<void>.delayed(const Duration(seconds: 4));
      await expectLater(
        b.$3.getTokenPreview(expired.token),
        throwsA(isA<InvitationExpired>()),
      );
      await expectLater(
        b.$3.claimToken(expired.token),
        throwsA(isA<InvitationExpired>()),
      );

      final raceId = await _sealed(a.$3, 'First claimant');
      final race = await a.$3.createOneTimeInvitation(capsuleId: raceId);
      final attempts = await Future.wait([
        b.$3.claimToken(race.token).then((_) => true, onError: (_) => false),
        c.$3.claimToken(race.token).then((_) => true, onError: (_) => false),
      ]);
      expect(attempts.where((value) => value).length, 1);
      final raceInvite = await a.$3.getInvitation(raceId, race.invitationId);
      expect(
        raceInvite.recipientUid,
        attempts.first ? recipientUid : c.$2.currentUser!.uid,
      );

      final accountId = await _sealed(a.$3, 'Old account path');
      final accountInvite = await a.$3.sendToAccount(
        capsuleId: accountId,
        recipientUid: recipientUid,
      );
      expect(accountInvite.channel, GiftInvitationChannel.account);
      expect(
        (await b.$3.getIncomingInvitations()).any(
          (item) => item.invitation.id == accountInvite.id,
        ),
        isTrue,
      );
    } finally {
      for (final session in [c, b, a]) {
        await session.$2.signOut();
        await session.$1.delete();
      }
    }
  });
}
