import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/memory_drop.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/animated_favorite_button.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/memory_hero.dart';
import '../widgets/section_header.dart';

class DropDetailsScreen extends ConsumerWidget {
  const DropDetailsScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final auth = ref.watch(authStateProvider);
    final body = auth.isLoading
        ? const Center(child: CircularProgressIndicator())
        : auth.value == null
        ? AuthRequiredView(message: strings.signInToViewDrops)
        : id.isEmpty
        ? _NotFoundState(message: strings.dropNotFound)
        : ref
              .watch(dropsProvider)
              .when(
                skipLoadingOnRefresh: false,
                skipLoadingOnReload: false,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_outlined, size: 48),
                        const SizedBox(height: 16),
                        Text(strings.loadError, textAlign: TextAlign.center),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => ref.invalidate(dropsProvider),
                          icon: const Icon(Icons.refresh),
                          label: Text(strings.retry),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (drops) {
                  for (final drop in drops) {
                    if (drop.id == id) return _DropContent(drop: drop);
                  }
                  return _NotFoundState(message: strings.dropNotFound);
                },
              );

    return Scaffold(appBar: AppBar(), body: body);
  }
}

class _NotFoundState extends StatelessWidget {
  const _NotFoundState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.search_off_rounded, size: 56),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}

class _DropContent extends ConsumerWidget {
  const _DropContent({required this.drop});

  final MemoryDrop drop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final heroForeground = theme.brightness == Brightness.dark
        ? Colors.white
        : colors.onSurface;
    final date = drop.createdAt == null
        ? null
        : MaterialLocalizations.of(context)
              .formatMediumDate(drop.createdAt!.toLocal());

    return AdaptiveContent(
      maxWidth: 760,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          MemoryHero(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        drop.locked
                            ? Icons.lock_outline_rounded
                            : Icons.auto_awesome_outlined,
                        color: heroForeground,
                      ),
                    ),
                    const Spacer(),
                    AnimatedFavoriteButton(
                      isFavorite: drop.isFavorite,
                      onPressed: () async {
                        final saved = await ref
                            .read(dropsProvider.notifier)
                            .toggleFavorite(drop);
                        if (!saved && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(strings.favoriteUpdateError),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  drop.title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: heroForeground,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: heroForeground.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        drop.location,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: heroForeground.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
                if (date != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: heroForeground.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        date,
                        style: TextStyle(
                          color: heroForeground.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    drop.locked ? strings.locked : strings.available,
                    style: TextStyle(
                      color: heroForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          SectionHeader(title: strings.messageLabel),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: drop.locked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          color: colors.secondary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          strings.dropLockedTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.dropLockedText,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ],
                    )
                  : Text(
                      drop.message.isEmpty
                          ? strings.dropAvailableText
                          : drop.message,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
