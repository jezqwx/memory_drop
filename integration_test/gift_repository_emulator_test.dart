import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:memory_drop/data/datasources/gift_capsule_firestore_data_source.dart';
import 'package:memory_drop/data/datasources/gift_firestore_paths.dart';
import 'package:memory_drop/data/datasources/gift_identity_firestore_data_source.dart';
import 'package:memory_drop/data/datasources/gift_invitation_firestore_data_source.dart';
import 'package:memory_drop/data/datasources/gift_invite_token_generator.dart';
import 'package:memory_drop/data/datasources/gift_token_firestore_data_source.dart';
import 'package:memory_drop/data/repositories/gift_capsule_repository_impl.dart';
import 'package:memory_drop/domain/entities/gift_capsule.dart';
import 'package:memory_drop/domain/entities/gift_failure.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'real Flutter repository uses only local Auth and Firestore emulators',
    (tester) async {
      final app = await Firebase.initializeApp(
        name: 'gift-emulator-test',
        options: const FirebaseOptions(
          apiKey: 'demo-api-key',
          appId: '1:123456789:android:abcdef',
          messagingSenderId: '123456789',
          projectId: 'demo-memory-drop',
        ),
      );
      final auth = FirebaseAuth.instanceFor(app: app);
      final firestore = FirebaseFirestore.instanceFor(app: app);
      await auth.useAuthEmulator('10.0.2.2', 9099);
      firestore.useFirestoreEmulator('10.0.2.2', 8089);
      firestore.settings = const Settings(persistenceEnabled: false);
      await auth.signOut();
      final paths = GiftFirestorePaths(firestore);
      final repository = GiftCapsuleRepositoryImpl(
        auth: auth,
        capsules: GiftCapsuleFirestoreDataSource(paths),
        invitations: GiftInvitationFirestoreDataSource(paths),
        identity: GiftIdentityFirestoreDataSource(paths),
        tokens: GiftTokenFirestoreDataSource(
          paths,
          const GiftInviteTokenGenerator(),
        ),
      );

      await expectLater(
        repository.getOwnCapsules(),
        throwsA(isA<NotAuthenticated>()),
      );
      final owner = await auth.signInAnonymously();
      final uid = owner.user!.uid;
      final unlockAt = DateTime.now().toUtc().add(const Duration(days: 2));
      final draft = await repository.createDraftWithContent(
        previewTitle: 'A visible title',
        message: 'Only the owner reads this',
        unlockAt: unlockAt,
      );
      expect(draft.lifecycle, CapsuleLifecycle.draft);
      expect(draft.ownerUid, uid);
      expect((await repository.getCapsule(draft.id)).id, draft.id);
      expect(
        (await repository.getContent(draft.id)).message,
        'Only the owner reads this',
      );
      expect(
        (await repository.getOwnCapsules()).any((item) => item.id == draft.id),
        true,
      );

      final edited = await repository.updateDraftWithContent(
        capsuleId: draft.id,
        previewTitle: 'Edited visible title',
        message: 'Edited private message',
        unlockAt: unlockAt,
      );
      expect(edited.previewTitle, 'Edited visible title');
      expect(
        (await repository.getContent(draft.id)).message,
        'Edited private message',
      );
      await expectLater(
        repository.updateDraftWithContent(
          capsuleId: draft.id,
          previewTitle: 'Must roll back',
          message: '',
          unlockAt: unlockAt,
        ),
        throwsA(isA<PermissionDenied>()),
      );
      expect(
        (await repository.getCapsule(draft.id)).previewTitle,
        'Edited visible title',
      );

      final sealed = await repository.sealCapsule(draft.id);
      expect(sealed.lifecycle, CapsuleLifecycle.sealed);
      await expectLater(
        repository.saveContent(capsuleId: draft.id, message: 'Changed'),
        throwsA(isA<PermissionDenied>()),
      );
      await expectLater(
        repository.sealCapsule(draft.id),
        throwsA(isA<PermissionDenied>()),
      );
      expect(
        (await repository.getContent(draft.id)).message,
        'Edited private message',
      );

      await auth.signOut();
      final second = await auth.signInAnonymously();
      expect(second.user!.uid, isNot(uid));
      await expectLater(
        repository.getCapsule(draft.id),
        throwsA(isA<PermissionDenied>()),
      );
      await expectLater(
        repository.getContent(draft.id),
        throwsA(isA<PermissionDenied>()),
      );
      expect(
        (await repository.getOwnCapsules()).where(
          (item) => item.id == draft.id,
        ),
        isEmpty,
      );
      await expectLater(
        repository.createDraftWithContent(
          previewTitle: 'Invalid',
          message: '',
          unlockAt: unlockAt,
        ),
        throwsA(isA<PermissionDenied>()),
      );
      expect(await repository.getOwnCapsules(), isEmpty);
      await auth.signOut();
    },
  );
}
