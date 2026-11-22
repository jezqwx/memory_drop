import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/gift_capsule_status.dart';
import '../widgets/gift_failure_text.dart';
import '../widgets/gift_invitation_status.dart';

class GiftCapsuleDetailsScreen extends ConsumerStatefulWidget {
  const GiftCapsuleDetailsScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<GiftCapsuleDetailsScreen> createState() =>
      _GiftCapsuleDetailsScreenState();
}

class _GiftCapsuleDetailsScreenState
    extends ConsumerState<GiftCapsuleDetailsScreen> {
  bool _sending = false;

  Future<void> _send(PublicProfile recipient) async {
    final strings = AppLocalizations.of(context)!;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || _sending) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.giftSendConfirmTitle),
        content: Text(strings.giftSendConfirm('@${recipient.handle}')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.giftCancelAction),
          ),
          FilledButton(
            key: const Key('gift_confirm_send'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.giftSend),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !mounted ||
        ref.read(authStateProvider).value?.uid != uid) {
      return;
    }
    setState(() => _sending = true);
    try {
      final invitation = await ref
          .read(giftCapsuleRepositoryProvider)
          .sendToAccount(capsuleId: widget.id, recipientUid: recipient.uid);
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      ref.invalidate(sentGiftInvitationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            invitation.status == GiftInvitationStatus.pending
                ? strings.giftSentSuccess
                : strings.giftAlreadySent,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(giftFailureText(error, strings))));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final auth = ref.watch(authStateProvider);
    final capsule = ref.watch(giftCapsuleProvider(widget.id));
    final recipient = auth.value == null
        ? null
        : ref.watch(
            selectedGiftRecipientProvider((auth.value!.uid, widget.id)),
          );
    final sent = recipient == null
        ? null
        : ref.watch(sentGiftInvitationsProvider);
    final existing = sent?.asData?.value
        .where(
          (invitation) =>
              invitation.capsuleId == widget.id &&
              invitation.ownerUid == auth.value?.uid &&
              invitation.recipientUid == recipient?.uid,
        )
        .firstOrNull;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: auth.isLoading
            ? const Center(child: CircularProgressIndicator())
            : auth.value == null
            ? AuthRequiredView(message: strings.giftNotAuthenticated)
            : AdaptiveContent(
                maxWidth: 700,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          key: const Key('gift_details_back'),
                          onPressed: () => context.go('/gift-capsules'),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            strings.giftDetails,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    capsule.when(
                      skipLoadingOnRefresh: false,
                      skipLoadingOnReload: false,
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (failure, _) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(giftFailureText(failure, strings)),
                        ),
                      ),
                      data: (item) {
                        if (item.ownerUid != auth.value!.uid) {
                          return Text(strings.giftPermissionDenied);
                        }
                        final date = DateFormat.yMMMd(
                          Localizations.localeOf(context).toString(),
                        ).add_jm().format(item.unlockAt.toLocal());
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(22),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.card_giftcard_rounded,
                                      color: scheme.secondary,
                                      size: 32,
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      item.previewTitle,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        Icon(
                                          giftCapsuleStatusIcon(item.lifecycle),
                                          size: 18,
                                          color: scheme.secondary,
                                        ),
                                        const SizedBox(width: 7),
                                        Text(
                                          giftCapsuleStatusLabel(
                                            item.lifecycle,
                                            strings,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_month_outlined,
                                          size: 18,
                                          color: scheme.secondary,
                                        ),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: Text(
                                            '${strings.giftOpenOn}: $date',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            if (item.lifecycle == CapsuleLifecycle.draft) ...[
                              FilledButton.icon(
                                key: const Key('gift_edit_draft'),
                                onPressed: () => context.go(
                                  '/gift-capsules/${item.id}/edit',
                                ),
                                icon: const Icon(Icons.edit_outlined),
                                label: Text(strings.giftEditDraft),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (item.lifecycle == CapsuleLifecycle.sealed) ...[
                              FilledButton.icon(
                                key: const Key('gift_share_capsule'),
                                onPressed: () => context.push(
                                  '/gift-capsules/${item.id}/share',
                                ),
                                icon: const Icon(Icons.ios_share_rounded),
                                label: Text(strings.giftShareCapsule),
                              ),
                              const SizedBox(height: 12),
                            ],
                            OutlinedButton.icon(
                              key: const Key('gift_choose_recipient'),
                              onPressed: () => context.push(
                                '/gift-capsules/${item.id}/recipient',
                              ),
                              icon: const Icon(Icons.person_search_rounded),
                              label: Text(strings.chooseRecipient),
                            ),
                            if (recipient != null) ...[
                              const SizedBox(height: 12),
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        strings.recipientSelected,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        recipient.displayName.isEmpty
                                            ? '@${recipient.handle}'
                                            : '${recipient.displayName} · @${recipient.handle}',
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        sent?.isLoading == true
                                            ? strings.giftCheckingInvitation
                                            : sent?.hasError == true
                                            ? giftFailureText(
                                                sent!.error!,
                                                strings,
                                              )
                                            : existing == null
                                            ? strings.selectedNotSent
                                            : giftInvitationStatusLabel(
                                                existing.status,
                                                strings,
                                              ),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                      if (sent?.hasError == true)
                                        TextButton(
                                          onPressed: () => ref.invalidate(
                                            sentGiftInvitationsProvider,
                                          ),
                                          child: Text(strings.retryAction),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (item.lifecycle == CapsuleLifecycle.sealed &&
                                recipient != null &&
                                sent?.asData != null &&
                                existing == null &&
                                recipient.uid != item.ownerUid) ...[
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                key: const Key('gift_send_account'),
                                onPressed: _sending
                                    ? null
                                    : () => _send(recipient),
                                icon: _sending
                                    ? const SizedBox.square(
                                        dimension: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.send_rounded),
                                label: Text(strings.giftSendMemory),
                              ),
                            ],
                            const SizedBox(height: 12),
                            OutlinedButton(
                              key: const Key('gift_view_list'),
                              onPressed: () => context.go('/gift-capsules'),
                              child: Text(strings.giftViewList),
                            ),
                            const SizedBox(height: 14),
                            if (recipient == null)
                              Text(
                                strings.giftNoSharingYet,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
