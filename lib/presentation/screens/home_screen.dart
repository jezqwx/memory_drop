import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/dashboard_hero.dart';
import '../widgets/dashboard_memory_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF070B19) : const Color(0xFFF7F8FF);
    final auth = ref.watch(authStateProvider);
    final dropsState = ref.watch(dropsProvider);
    final email = auth.value?.email;
    final uid = auth.value?.uid;
    final editedName = uid == null
        ? null
        : ref.watch(profileNameOverrideProvider(uid));
    final displayName = (editedName ?? auth.value?.displayName)?.trim();
    final greeting =
        '${strings.homeGreeting}, ${displayName?.isNotEmpty == true ? displayName : _displayName(email, strings.appName)}';

    return Scaffold(
      backgroundColor: background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? [const Color(0xFF10142B), background, background]
                : [const Color(0xFFF0F0FF), background, background],
            stops: const [0, 0.48, 1],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: AdaptiveContent(
            maxWidth: 820,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
              children: [
                _DashboardHeader(
                  email: email,
                  displayName: displayName,
                  onSearch: () => context.go('/drops'),
                  onAvatar: () => context.go('/profile'),
                ),
                const SizedBox(height: 5),
                DashboardHero(
                  greeting: greeting,
                  title: strings.homeMomentsTitle,
                  subtitle: strings.homeMomentsSubtitle,
                ),
                const SizedBox(height: 8),
                _CreateButton(
                  label: strings.createDrop,
                  onTap: () => context.go('/create'),
                ),
                const SizedBox(height: 19),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.recentMemories,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/drops'),
                      child: Text(strings.viewAll),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (auth.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (auth.value == null)
                  _HomeNote(
                    icon: Icons.lock_outline_rounded,
                    message: strings.signInToViewDrops,
                    action: strings.signIn,
                    onAction: () => context.go('/login'),
                  )
                else
                  dropsState.when(
                    skipLoadingOnRefresh: false,
                    skipLoadingOnReload: false,
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (_, _) => _HomeNote(
                      icon: Icons.cloud_off_outlined,
                      message: strings.loadError,
                      action: strings.retry,
                      onAction: () => ref.invalidate(dropsProvider),
                    ),
                    data: (drops) => drops.isEmpty
                        ? _HomeNote(
                            icon: Icons.auto_awesome_outlined,
                            message: strings.noMemories,
                          )
                        : Column(
                            children: [
                              for (final drop in drops.take(3))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: DashboardMemoryCard(
                                    drop: drop,
                                    onTap: () =>
                                        context.push('/drops/${drop.id}'),
                                    onFavoritePressed: () async {
                                      final saved = await ref
                                          .read(dropsProvider.notifier)
                                          .toggleFavorite(drop);
                                      if (!saved && context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  strings.favoriteUpdateError,
                                                ),
                                              ),
                                            );
                                      }
                                    },
                                  ),
                                ),
                            ],
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _displayName(String? email, String fallback) {
    final localPart = email?.split('@').first.trim();
    if (localPart == null ||
        localPart.isEmpty ||
        localPart.length > 18 ||
        localPart.contains(RegExp(r'[0-9._-]'))) {
      return fallback;
    }
    return '${localPart[0].toUpperCase()}${localPart.substring(1)}';
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.email,
    required this.displayName,
    required this.onSearch,
    required this.onAvatar,
  });

  final String? email;
  final String? displayName;
  final VoidCallback onSearch;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? Colors.white : const Color(0xFF171D3B);
    final localPart = email?.split('@').first;
    final initial = displayName?.isNotEmpty == true
        ? displayName!.characters.first.toUpperCase()
        : localPart == null || localPart.isEmpty
        ? null
        : localPart[0].toUpperCase();

    return SizedBox(
      height: 50,
      child: Row(
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9D80FF), Color(0xFF5E48F5)],
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C5CFF).withValues(alpha: 0.24),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              strings.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: onSearch,
            tooltip: strings.searchHint,
            icon: Icon(Icons.search_rounded, color: foreground, size: 25),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: strings.profile,
            child: InkWell(
              onTap: onAvatar,
              customBorder: const CircleBorder(),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: dark
                    ? const Color(0xFF4C427D)
                    : const Color(0xFFE1DBFF),
                child: initial == null
                    ? Icon(Icons.person_rounded, color: foreground, size: 20)
                    : Text(
                        initial,
                        style: TextStyle(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  const _CreateButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6551F6), Color(0xFF9365FC)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7058F7).withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_rounded, color: Colors.white, size: 25),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _HomeNote extends StatelessWidget {
  const _HomeNote({
    required this.icon,
    required this.message,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ),
          if (action != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      ),
    );
  }
}
