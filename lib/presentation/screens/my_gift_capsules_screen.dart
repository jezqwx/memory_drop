import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/gift_capsule.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/gift_capsule_status.dart';
import '../widgets/gift_failure_text.dart';

class MyGiftCapsulesScreen extends ConsumerWidget {
  const MyGiftCapsulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final auth = ref.watch(authStateProvider);
    final capsules = ref.watch(ownGiftCapsulesProvider);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: auth.isLoading
            ? const Center(child: CircularProgressIndicator())
            : auth.value == null
            ? AuthRequiredView(message: strings.giftNotAuthenticated)
            : AdaptiveContent(
                child: RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(ownGiftCapsulesProvider),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                    children: [
                      Row(
                        children: [
                          IconButton(
                            key: const Key('gift_list_back'),
                            onPressed: () => context.go('/drops'),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              strings.giftMyCapsules,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        key: const Key('gift_list_create'),
                        onPressed: () => context.go('/gift-capsules/create'),
                        icon: const Icon(Icons.card_giftcard_rounded),
                        label: Text(strings.giftCreateAction),
                      ),
                      const SizedBox(height: 20),
                      capsules.when(
                        skipLoadingOnRefresh: false,
                        skipLoadingOnReload: false,
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        error: (error, _) => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.cloud_off_outlined,
                                  color: scheme.secondary,
                                  size: 34,
                                ),
                                const SizedBox(height: 8),
                                Text(giftFailureText(error, strings)),
                                TextButton(
                                  onPressed: () =>
                                      ref.invalidate(ownGiftCapsulesProvider),
                                  child: Text(strings.retry),
                                ),
                              ],
                            ),
                          ),
                        ),
                        data: (items) {
                          final owned =
                              items
                                  .where(
                                    (item) => item.ownerUid == auth.value!.uid,
                                  )
                                  .toList()
                                ..sort(
                                  (a, b) => b.createdAt.compareTo(a.createdAt),
                                );
                          if (owned.isEmpty) {
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(30),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.card_giftcard_outlined,
                                      size: 38,
                                      color: scheme.secondary,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      strings.giftEmpty,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: [
                              for (final capsule in owned) ...[
                                _GiftCapsuleCard(capsule: capsule),
                                const SizedBox(height: 12),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _GiftCapsuleCard extends StatelessWidget {
  const _GiftCapsuleCard({required this.capsule});

  final GiftCapsule capsule;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString())
        .add_jm()
        .format(capsule.unlockAt.toLocal());
    return Card(
      child: InkWell(
        key: Key('gift_card_${capsule.id}'),
        onTap: () => context.go('/gift-capsules/${capsule.id}'),
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: scheme.secondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      capsule.previewTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${strings.giftOpenOn}: $date',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          giftCapsuleStatusIcon(capsule.lifecycle),
                          size: 15,
                          color: scheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          giftCapsuleStatusLabel(capsule.lifecycle, strings),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
