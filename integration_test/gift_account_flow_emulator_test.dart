import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:memory_drop/core/config/gift_emulator_config.dart';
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
  String email, {
  bool existing = false,
}) async {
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
  if (existing) {
    await auth.signInWithEmailAndPassword(
      email: email,
      password: 'TestPassword123!',
    );
  } else {
    await auth.createUserWithEmailAndPassword(
      email: email,
      password: 'TestPassword123!',
    );
  }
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

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'three real UIDs send, accept, decline, revoke and enforce date',
    (tester) async {
      final suffix = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
      final a = await _account('gift-a-$suffix', 'a-$suffix@example.test');
      final b = await _account('gift-b-$suffix', 'b-$suffix@example.test');
      final c = await _account('gift-c-$suffix', 'c-$suffix@example.test');
      final sessions = [a, b, c];
      try {
        final ownerUid = a.$2.currentUser!.uid;
        final recipientUid = b.$2.currentUser!.uid;
        final thirdUid = c.$2.currentUser!.uid;
        expect({ownerUid, recipientUid, thirdUid}.length, 3);
        await a.$3.createPublicProfile(handle: 'a_$suffix', displayName: 'A');
        await b.$3.createPublicProfile(handle: 'b_$suffix', displayName: 'B');
        expect((await a.$3.findUserByHandle('b_$suffix'))?.uid, recipientUid);

        final unlockAt = DateTime.now().toUtc().add(
          const Duration(seconds: 18),
        );
        final draft = await a.$3.createDraftWithContent(
          previewTitle: 'Shared evening',
          message: 'Secret from A',
          unlockAt: unlockAt,
        );
        await a.$3.sealCapsule(draft.id);
        final invite = await a.$3.sendToAccount(
          capsuleId: draft.id,
          recipientUid: recipientUid,
        );
        expect(invite.status, GiftInvitationStatus.pending);
        expect(invite.id, '${draft.id}_$recipientUid');
        await expectLater(
          a.$3.sendToAccount(capsuleId: draft.id, recipientUid: recipientUid),
          throwsA(isA<AlreadySent>()),
        );
        final inbox = await b.$3.getIncomingInvitations();
        expect(inbox.single.previewTitle, 'Shared evening');
        expect(inbox.single.invitation.id, invite.id);
        await expectLater(
          c.$3.getCapsule(draft.id),
          throwsA(isA<PermissionDenied>()),
        );
        await expectLater(
          c.$3.acceptInvitation(capsuleId: draft.id, invitationId: invite.id),
          throwsA(isA<PermissionDenied>()),
        );
        await b.$3.acceptInvitation(
          capsuleId: draft.id,
          invitationId: invite.id,
        );
        expect((await b.$3.getCapsule(draft.id)).id, draft.id);
        await expectLater(
          b.$3.acceptInvitation(capsuleId: draft.id, invitationId: invite.id),
          throwsA(isA<AlreadyAccepted>()),
        );
        if (DateTime.now().toUtc().isBefore(unlockAt)) {
          await expectLater(
            b.$3.checkContentAccess(draft.id),
            throwsA(isA<CapsuleLocked>()),
          );
          await expectLater(
            b.$3.getContent(draft.id),
            throwsA(isA<CapsuleLocked>()),
          );
          await Future<void>.delayed(
            unlockAt.difference(DateTime.now().toUtc()) +
                const Duration(seconds: 2),
          );
        }
        final later = await _account(
          'gift-b-later-$suffix',
          'b-$suffix@example.test',
          existing: true,
        );
        sessions.add(later);
        expect(later.$2.currentUser!.uid, recipientUid);
        await later.$3.checkContentAccess(draft.id);
        expect((await later.$3.getContent(draft.id)).message, 'Secret from A');
        await expectLater(
          c.$3.getContent(draft.id),
          throwsA(isA<PermissionDenied>()),
        );
        await a.$3.revokeInvitation(
          capsuleId: draft.id,
          invitationId: invite.id,
        );
        final afterRevoke = await _account(
          'gift-b-revoked-$suffix',
          'b-$suffix@example.test',
          existing: true,
        );
        sessions.add(afterRevoke);
        await expectLater(
          afterRevoke.$3.checkContentAccess(draft.id),
          throwsA(isA<PermissionDenied>()),
        );
        await expectLater(
          afterRevoke.$3.getContent(draft.id),
          throwsA(isA<PermissionDenied>()),
        );
        expect(
          (await b.$3.getIncomingInvitations()).single.invitation.status,
          GiftInvitationStatus.revoked,
        );

        final declined = await a.$3.createDraftWithContent(
          previewTitle: 'Decline me',
          message: 'Private',
          unlockAt: DateTime.now().toUtc().add(const Duration(days: 1)),
        );
        await a.$3.sealCapsule(declined.id);
        final declineInvite = await a.$3.sendToAccount(
          capsuleId: declined.id,
          recipientUid: recipientUid,
        );
        await b.$3.declineInvitation(
          capsuleId: declined.id,
          invitationId: declineInvite.id,
        );
        await expectLater(
          b.$3.getCapsule(declined.id),
          throwsA(isA<PermissionDenied>()),
        );
        expect(
          (await a.$3.getSentInvitations())
              .where((item) => item.capsuleId == declined.id)
              .single
              .status,
          GiftInvitationStatus.declined,
        );

        final racing = await a.$3.createDraftWithContent(
          previewTitle: 'Race',
          message: 'Race private',
          unlockAt: DateTime.now().toUtc().add(const Duration(days: 1)),
        );
        await a.$3.sealCapsule(racing.id);
        final raceInvite = await a.$3.sendToAccount(
          capsuleId: racing.id,
          recipientUid: recipientUid,
        );
        await Future.wait([
          b.$3
              .acceptInvitation(
                capsuleId: racing.id,
                invitationId: raceInvite.id,
              )
              .then((_) {}, onError: (_) {}),
          a.$3
              .revokeInvitation(
                capsuleId: racing.id,
                invitationId: raceInvite.id,
              )
              .then((_) {}, onError: (_) {}),
        ]);
        expect(
          (await a.$3.getInvitation(racing.id, raceInvite.id)).status,
          GiftInvitationStatus.revoked,
        );
        await expectLater(
          b.$3.getCapsule(racing.id),
          throwsA(isA<PermissionDenied>()),
        );
      } finally {
        for (final session in sessions.reversed) {
          await session.$2.signOut();
          await session.$1.delete();
        }
      }
    },
  );
}
