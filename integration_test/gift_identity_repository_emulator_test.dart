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
import 'package:memory_drop/domain/entities/gift_failure.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'real repository registers and finds unique public IDs on emulator',
    (tester) async {
      final app = await Firebase.initializeApp(
        name: 'gift-identity-emulator-test',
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
      final repo = GiftCapsuleRepositoryImpl(
        auth: auth,
        capsules: GiftCapsuleFirestoreDataSource(paths),
        invitations: GiftInvitationFirestoreDataSource(paths),
        identity: GiftIdentityFirestoreDataSource(paths),
        tokens: GiftTokenFirestoreDataSource(
          paths,
          const GiftInviteTokenGenerator(),
        ),
      );
      final suffix = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
      final firstHandle = 'a_$suffix';
      final secondHandle = 'b_$suffix';
      final firstUid = (await auth.signInAnonymously()).user!.uid;
      expect(await repo.getOwnPublicProfile(), isNull);
      expect(await repo.isHandleAvailable(firstHandle), isTrue);
      final first = await repo.createPublicProfile(
        handle: '@${firstHandle.toUpperCase()}',
        displayName: '',
      );
      expect(first.uid, firstUid);
      expect(first.handle, firstHandle);
      expect((await repo.getOwnPublicProfile())?.uid, firstUid);
      await expectLater(
        repo.createPublicProfile(
          handle: secondHandle,
          displayName: 'Duplicate',
        ),
        throwsA(isA<ProfileAlreadyExists>()),
      );

      await auth.signOut();
      final secondUid = (await auth.signInAnonymously()).user!.uid;
      expect(secondUid, isNot(firstUid));
      await expectLater(
        repo.createPublicProfile(handle: firstHandle, displayName: 'Taken'),
        throwsA(isA<HandleAlreadyTaken>()),
      );
      final second = await repo.createPublicProfile(
        handle: secondHandle,
        displayName: 'Second',
      );
      expect(second.uid, secondUid);
      expect(
        (await repo.findUserByHandle('@${firstHandle.toUpperCase()}'))?.uid,
        firstUid,
      );
      expect((await repo.findUserByHandle(secondHandle))?.uid, secondUid);
      expect(await repo.isHandleAvailable(firstHandle), isFalse);
      expect((await repo.getOwnPublicProfile())?.handle, second.handle);
      await auth.signOut();
      await app.delete();
    },
  );
}
