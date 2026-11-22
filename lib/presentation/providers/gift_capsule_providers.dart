import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/gift_capsule_firestore_data_source.dart';
import '../../data/datasources/gift_firestore_paths.dart';
import '../../data/datasources/gift_identity_firestore_data_source.dart';
import '../../data/datasources/gift_invitation_firestore_data_source.dart';
import '../../data/datasources/gift_invite_token_generator.dart';
import '../../data/datasources/gift_token_firestore_data_source.dart';
import '../../data/repositories/gift_capsule_repository_impl.dart';
import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../../domain/entities/gift_inbox_item.dart';
import '../../domain/repositories/gift_capsule_repository.dart';
import 'auth_provider.dart';
import 'drop_providers.dart';

final giftFirestorePathsProvider = Provider<GiftFirestorePaths>(
  (ref) => GiftFirestorePaths(ref.watch(firestoreProvider)),
);
final giftCapsuleDataSourceProvider = Provider<GiftCapsuleFirestoreDataSource>(
  (ref) =>
      GiftCapsuleFirestoreDataSource(ref.watch(giftFirestorePathsProvider)),
);
final giftInvitationDataSourceProvider =
    Provider<GiftInvitationFirestoreDataSource>(
      (ref) => GiftInvitationFirestoreDataSource(
        ref.watch(giftFirestorePathsProvider),
      ),
    );
final giftIdentityDataSourceProvider =
    Provider<GiftIdentityFirestoreDataSource>(
      (ref) => GiftIdentityFirestoreDataSource(
        ref.watch(giftFirestorePathsProvider),
      ),
    );
final giftTokenGeneratorProvider = Provider<GiftInviteTokenGenerator>(
  (ref) => const GiftInviteTokenGenerator(),
);
final giftTokenDataSourceProvider = Provider<GiftTokenFirestoreDataSource>(
  (ref) => GiftTokenFirestoreDataSource(
    ref.watch(giftFirestorePathsProvider),
    ref.watch(giftTokenGeneratorProvider),
  ),
);
final giftCapsuleRepositoryProvider = Provider<GiftCapsuleRepository>(
  (ref) => GiftCapsuleRepositoryImpl(
    auth: ref.watch(firebaseAuthProvider),
    capsules: ref.watch(giftCapsuleDataSourceProvider),
    invitations: ref.watch(giftInvitationDataSourceProvider),
    identity: ref.watch(giftIdentityDataSourceProvider),
    tokens: ref.watch(giftTokenDataSourceProvider),
  ),
);

/// Replaceable in widget tests; never used to authorize content access.
final giftClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final ownPublicProfileProvider = FutureProvider.autoDispose
    .family<PublicProfile?, String>((ref, uid) async {
      final currentUid = await _currentGiftUid(ref);
      if (currentUid != uid) throw const NotAuthenticated();
      final profile = await ref
          .read(giftCapsuleRepositoryProvider)
          .getOwnPublicProfile();
      if (ref.read(authStateProvider).value?.uid != uid) {
        throw const NotAuthenticated();
      }
      return profile;
    });

final giftHandleAvailableProvider = FutureProvider.autoDispose
    .family<bool, (String, String)>((ref, key) async {
      if (await _currentGiftUid(ref) != key.$1) throw const NotAuthenticated();
      return ref.read(giftCapsuleRepositoryProvider).isHandleAvailable(key.$2);
    });

final giftRecipientSearchProvider = FutureProvider.autoDispose
    .family<PublicProfile?, (String, String)>((ref, key) async {
      if (await _currentGiftUid(ref) != key.$1) throw const NotAuthenticated();
      final profile = await ref
          .read(giftCapsuleRepositoryProvider)
          .findUserByHandle(key.$2);
      if (ref.read(authStateProvider).value?.uid != key.$1) {
        throw const NotAuthenticated();
      }
      return profile;
    });

final giftPublicProfileByUidProvider = FutureProvider.autoDispose
    .family<PublicProfile?, (String, String)>((ref, key) async {
      if (await _currentGiftUid(ref) != key.$1) throw const NotAuthenticated();
      final profile = await ref
          .read(giftCapsuleRepositoryProvider)
          .getPublicProfile(key.$2);
      if (ref.read(authStateProvider).value?.uid != key.$1) {
        throw const NotAuthenticated();
      }
      return profile;
    });

class SelectedGiftRecipient extends Notifier<PublicProfile?> {
  @override
  PublicProfile? build() {
    ref.listen(authStateProvider, (previous, next) {
      if (previous?.value?.uid != next.value?.uid) state = null;
    });
    return null;
  }

  void select(PublicProfile profile) => state = profile;
}

final selectedGiftRecipientProvider =
    NotifierProvider.family<
      SelectedGiftRecipient,
      PublicProfile?,
      (String, String)
    >((key) => SelectedGiftRecipient());

Future<String> _currentGiftUid(Ref ref) async {
  final user = await ref.watch(authStateProvider.future);
  return user?.uid ?? (throw const NotAuthenticated());
}

final ownGiftCapsulesProvider = FutureProvider.autoDispose<List<GiftCapsule>>((
  ref,
) async {
  await _currentGiftUid(ref);
  return ref.read(giftCapsuleRepositoryProvider).getOwnCapsules();
});

final sentGiftInvitationsProvider =
    FutureProvider.autoDispose<List<GiftInvitation>>((ref) async {
      await _currentGiftUid(ref);
      return ref.read(giftCapsuleRepositoryProvider).getSentInvitations();
    });

final incomingGiftInvitationsProvider =
    FutureProvider.autoDispose<List<GiftInboxItem>>((ref) async {
      await _currentGiftUid(ref);
      return ref.read(giftCapsuleRepositoryProvider).getIncomingInvitations();
    });

final giftCapsuleProvider = FutureProvider.autoDispose
    .family<GiftCapsule, String>((ref, id) async {
      await _currentGiftUid(ref);
      return ref.read(giftCapsuleRepositoryProvider).getCapsule(id);
    });

final giftContentForUserProvider = FutureProvider.autoDispose
    .family<GiftCapsuleContent, (String, String)>((ref, key) async {
      final uid = await _currentGiftUid(ref);
      if (uid != key.$1) throw const NotAuthenticated();
      final content = await ref
          .read(giftCapsuleRepositoryProvider)
          .getContent(key.$2);
      if (ref.read(authStateProvider).value?.uid != uid) {
        throw const NotAuthenticated();
      }
      return content;
    });

/// A changed UID selects a new cache key and never exposes the old text.
/// Refresh also hides any previously loaded payload until the server responds.
final giftContentProvider = Provider.autoDispose
    .family<AsyncValue<GiftCapsuleContent>, String>((ref, id) {
      final auth = ref.watch(authStateProvider);
      if (auth.isLoading) return const AsyncLoading();
      if (auth.hasError) return AsyncError(auth.error!, auth.stackTrace!);
      final uid = auth.value?.uid;
      if (uid == null) {
        return AsyncError(const NotAuthenticated(), StackTrace.current);
      }
      final content = ref.watch(giftContentForUserProvider((uid, id)));
      return content.isLoading ? const AsyncLoading() : content;
    });

enum GiftViewStatus {
  loading,
  data,
  empty,
  error,
  permissionDenied,
  offline,
  invitationExpired,
  invitationRevoked,
  capsuleLocked,
  capsuleAvailable,
}

GiftViewStatus giftViewStatus<T>(
  AsyncValue<T> value, {
  bool Function(T)? isEmpty,
  bool content = false,
}) {
  if (value.isLoading) return GiftViewStatus.loading;
  if (value.hasError) {
    final error = value.error;
    if (error is PermissionDenied) return GiftViewStatus.permissionDenied;
    if (error is NetworkUnavailable) return GiftViewStatus.offline;
    if (error is InvitationExpired) return GiftViewStatus.invitationExpired;
    if (error is InvitationRevoked) return GiftViewStatus.invitationRevoked;
    if (error is CapsuleLocked) return GiftViewStatus.capsuleLocked;
    return GiftViewStatus.error;
  }
  final data = value.value;
  if (data == null || (isEmpty?.call(data) ?? false)) {
    return GiftViewStatus.empty;
  }
  return content ? GiftViewStatus.capsuleAvailable : GiftViewStatus.data;
}
