import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/gift_inbox_item.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/gift_failure_text.dart';
import '../widgets/gift_invitation_status.dart';

class CapsuleInboxScreen extends ConsumerWidget {
  const CapsuleInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final uid = ref.watch(authStateProvider).value?.uid;
    final incoming = ref.watch(incomingGiftInvitationsProvider);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: uid == null
            ? AuthRequiredView(message: strings.giftNotAuthenticated)
            : AdaptiveContent(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(incomingGiftInvitationsProvider);
                    await ref.read(incomingGiftInvitationsProvider.future);
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.go('/drops'),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          Expanded(
                            child: Text(
                              strings.giftReceived,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      incoming.when(
                        skipLoadingOnRefresh: false,
                        skipLoadingOnReload: false,
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, _) => Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Text(giftFailureText(error, strings)),
                                TextButton(
                                  onPressed: () => ref.invalidate(
                                    incomingGiftInvitationsProvider,
                                  ),
                                  child: Text(strings.retryAction),
                                ),
                              ],
                            ),
                          ),
                        ),
                        data: (items) {
                          final own =
                              items
                                  .where(
                                    (item) =>
                                        item.invitation.recipientUid == uid,
                                  )
                                  .toList()
                                ..sort(
                                  (a, b) =>
                                      b.receivedAt.compareTo(a.receivedAt),
                                );
                          if (own.isEmpty) {
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(30),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.card_giftcard_outlined,
                                      size: 38,
                                      color: theme.colorScheme.secondary,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      strings.giftInboxEmpty,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: [
                              for (final item in own) ...[
                                _InboxCard(item: item, uid: uid),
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

class _InboxCard extends ConsumerWidget {
  const _InboxCard({required this.item, required this.uid});
  final GiftInboxItem item;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final profile = ref.watch(
      giftPublicProfileByUidProvider((uid, item.invitation.ownerUid)),
    );
    final sender = profile.asData?.value;
    final senderText = sender == null
        ? strings.giftSenderFallback
        : sender.displayName.isEmpty
        ? '@${sender.handle}'
        : '${sender.displayName} · @${sender.handle}';
    final sentDate = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).add_jm().format(item.receivedAt.toLocal());
    return Card(
      child: InkWell(
        key: Key('gift_inbox_${item.invitation.id}'),
        onTap: () => context.push('/gift-capsules/inbox/${item.invitation.id}'),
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
                      item.previewTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${strings.giftFrom}: $senderText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(sentDate, style: theme.textTheme.bodySmall),
                    Text(strings.giftOpeningCondition,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          giftInvitationStatusIcon(item.invitation.status),
                          size: 15,
                          color: scheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            giftInvitationStatusLabel(
                              item.invitation.status,
                              strings,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.secondary,
                            ),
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
