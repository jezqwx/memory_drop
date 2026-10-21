import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/memory_card.dart';
import '../widgets/memory_hero.dart';
import '../widgets/section_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final auth = ref.watch(authStateProvider);
    final dropsState = ref.watch(dropsProvider);
    final heroForeground = theme.brightness == Brightness.dark
        ? Colors.white
        : colors.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, color: colors.secondary, size: 26),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                strings.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: strings.settings,
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AdaptiveContent(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            MemoryHero(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.wb_twilight_outlined,
                      color: heroForeground,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    strings.homeMomentsTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: heroForeground,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    strings.homeMomentsSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: heroForeground.withValues(alpha: 0.78),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 26),
                  FilledButton.icon(
                    onPressed: () => context.go('/create'),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(strings.createDrop),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            SectionHeader(
              title: strings.recentMemories,
              actionLabel: strings.viewAll,
              onAction: () => context.go('/drops'),
            ),
            const SizedBox(height: 12),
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
                              child: MemoryCard(
                                drop: drop,
                                compact: true,
                                onTap: () => context.push('/drops/${drop.id}'),
                              ),
                            ),
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, color: colors.secondary),
            const SizedBox(width: 14),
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
      ),
    );
  }
}
