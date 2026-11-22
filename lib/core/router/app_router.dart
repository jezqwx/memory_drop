import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/create_drop_screen.dart';
import '../../presentation/screens/create_gift_capsule_screen.dart';
import '../../presentation/screens/my_gift_capsules_screen.dart';
import '../../presentation/screens/gift_capsule_details_screen.dart';
import '../../presentation/screens/gift_recipient_selection_screen.dart';
import '../../presentation/screens/capsule_inbox_screen.dart';
import '../../presentation/screens/gift_invitation_screen.dart';
import '../../presentation/screens/sent_gift_capsules_screen.dart';
import '../../presentation/screens/share_gift_capsule_screen.dart';
import '../../presentation/screens/claim_gift_capsule_screen.dart';
import '../../presentation/screens/create_memory_drop_id_screen.dart';
import '../config/gift_capsules_feature.dart';
import '../../presentation/screens/about_screen.dart';
import '../../presentation/screens/drop_details_screen.dart';
import '../../presentation/screens/edit_profile_screen.dart';
import '../../presentation/screens/help_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/login_screen.dart';
import '../../presentation/screens/location_picker_screen.dart';
import '../../presentation/models/location_selection.dart';
import '../../presentation/screens/my_drops_screen.dart';
import '../../presentation/screens/notifications_screen.dart';
import '../../presentation/screens/privacy_screen.dart';
import '../../presentation/screens/profile_screen.dart';
import '../../presentation/screens/register_screen.dart';
import '../../presentation/screens/welcome_screen.dart';
import '../../presentation/screens/settings_screen.dart';
import '../../presentation/widgets/main_navigation_shell.dart';
import '../../presentation/providers/auth_provider.dart';

class _AuthRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final authRefreshNotifier = _AuthRefreshNotifier();
  String? pendingClaimToken;
  String? activeClaimUid;
  bool skipClaimFromLogout = false;
  late final GoRouter router;

  ref.listen(authStateProvider, (previous, next) {
    if (previous?.value?.uid != null &&
        previous?.value?.uid != next.value?.uid) {
      skipClaimFromLogout =
          next.value?.uid == null &&
          activeClaimUid != null &&
          router.routeInformationProvider.value.uri.path.startsWith(
            '/gift/claim/',
          );
      pendingClaimToken = null;
      activeClaimUid = null;
    }
    authRefreshNotifier.refresh();
  });

  router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/welcome',
    refreshListenable: authRefreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final location = state.matchedLocation;
      if ((location.startsWith('/gift-capsules') ||
              location.startsWith('/gift/')) &&
          !ref.read(giftCapsulesEnabledProvider)) {
        return '/drops';
      }
      if (authState.isLoading && location == '/') return '/welcome';
      if (authState.isLoading) return null;
      final isAuthenticated = authState.value != null;

      if (!isAuthenticated &&
          (location == '/profile' ||
              location == '/edit-profile' ||
              location == '/profile/memory-drop-id')) {
        return '/login';
      }
      if (!isAuthenticated && location.startsWith('/gift-capsules')) {
        return '/login';
      }
      if (!isAuthenticated && location.startsWith('/gift/')) {
        if (location.startsWith('/gift/claim/') && !skipClaimFromLogout) {
          pendingClaimToken = state.pathParameters['token'];
        }
        skipClaimFromLogout = false;
        activeClaimUid = null;
        return '/login';
      }
      if (isAuthenticated && location.startsWith('/gift/claim/')) {
        activeClaimUid = authState.value!.uid;
      }
      if (!isAuthenticated && location == '/') return '/welcome';
      if (isAuthenticated && location == '/welcome') return '/';
      if (isAuthenticated &&
          (location == '/login' || location == '/register')) {
        if (pendingClaimToken != null) {
          final token = pendingClaimToken!;
          pendingClaimToken = null;
          return '/gift/claim/${Uri.encodeComponent(token)}';
        }
        return '/profile';
      }
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainNavigationShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/drops',
                builder: (context, state) => const MyDropsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        DropDetailsScreen(id: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/create',
                builder: (context, state) => const CreateDropScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'memory-drop-id',
                    parentNavigatorKey: rootNavigatorKey,
                    redirect: (context, state) =>
                        ref.read(giftCapsulesEnabledProvider)
                        ? null
                        : '/profile',
                    builder: (context, state) =>
                        const CreateMemoryDropIdScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/gift-capsules',
        builder: (context, state) => const MyGiftCapsulesScreen(),
        routes: [
          GoRoute(
            path: 'inbox',
            builder: (context, state) => const CapsuleInboxScreen(),
            routes: [
              GoRoute(
                path: ':invitationId',
                builder: (context, state) => GiftInvitationScreen(
                  invitationId: state.pathParameters['invitationId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'sent',
            builder: (context, state) => const SentGiftCapsulesScreen(),
          ),
          GoRoute(
            path: 'create',
            builder: (context, state) => CreateGiftCapsuleScreen(
              prefill: state.extra is GiftCapsulePrefill
                  ? state.extra as GiftCapsulePrefill
                  : null,
            ),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) =>
                CreateGiftCapsuleScreen(capsuleId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: ':id/recipient',
            builder: (context, state) => GiftRecipientSelectionScreen(
              capsuleId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: ':id/share',
            builder: (context, state) =>
                ShareGiftCapsuleScreen(capsuleId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                GiftCapsuleDetailsScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/gift/enter',
        builder: (context, state) => const ClaimGiftCapsuleScreen(),
      ),
      GoRoute(
        path: '/gift/claim/:token',
        builder: (context, state) =>
            ClaimGiftCapsuleScreen(initialToken: state.pathParameters['token']),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(path: '/help', builder: (context, state) => const HelpScreen()),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/location-picker',
        builder: (context, state) => LocationPickerScreen(
          viewSelection: state.extra is LocationSelection
              ? state.extra as LocationSelection
              : null,
        ),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authRefreshNotifier.dispose();
  });
  return router;
});
