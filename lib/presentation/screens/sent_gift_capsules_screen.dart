import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/gift_failure_text.dart';
import '../widgets/gift_invitation_status.dart';

class SentGiftCapsulesScreen extends ConsumerWidget {
  const SentGiftCapsulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final uid = ref.watch(authStateProvider).value?.uid;
    final sent = ref.watch(sentGiftInvitationsProvider);
    final capsules = ref.watch(ownGiftCapsulesProvider);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: uid == null
            ? AuthRequiredView(message: strings.giftNotAuthenticated)
            : AdaptiveContent(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(sentGiftInvitationsProvider);
                    ref.invalidate(ownGiftCapsulesProvider);
                    await ref.read(sentGiftInvitationsProvider.future);
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          Expanded(
                            child: Text(
                              strings.giftSent,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (sent.isLoading || capsules.isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (sent.hasError || capsules.hasError)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Text(
                                  giftFailureText(
                                    sent.error ?? capsules.error!,
                                    strings,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    ref.invalidate(sentGiftInvitationsProvider);
                                    ref.invalidate(ownGiftCapsulesProvider);
                                  },
                                  child: Text(strings.retryAction),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Builder(
                          builder: (context) {
                            final owned = {
                              for (final item in capsules.value!)
                                if (item.ownerUid == uid) item.id: item,
                            };
                            final items =
                                sent.value!
                                    .where(
                                      (invitation) =>
                                          invitation.ownerUid == uid &&
                                          owned.containsKey(
                                            invitation.capsuleId,
                                          ),
                                    )
                                    .toList()
                                  ..sort(
                                    (a, b) =>
                                        b.createdAt.compareTo(a.createdAt),
                                  );
                            if (items.isEmpty) {
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(30),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.outbox_outlined,
                                        size: 38,
                                        color: theme.colorScheme.secondary,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        strings.giftSentEmpty,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return Column(
                              children: [
                                for (final invitation in items) ...[
                                  _SentCard(
                                    invitation: invitation,
                                    capsule: owned[invitation.capsuleId]!,
                                    uid: uid,
                                  ),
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

class _SentCard extends ConsumerStatefulWidget {
  const _SentCard({
    required this.invitation,
    required this.capsule,
    required this.uid,
  });
  final GiftInvitation invitation;
  final GiftCapsule capsule;
  final String uid;

  @override
  ConsumerState<_SentCard> createState() => _SentCardState();
}

class _SentCardState extends ConsumerState<_SentCard> {
  bool _busy = false;

  Future<void> _revoke() async {
    if (_busy) return;
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.giftRevokeConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.giftCancelAction),
          ),
          FilledButton(
            key: const Key('gift_confirm_revoke'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.giftRevoke),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !mounted ||
        ref.read(authStateProvider).value?.uid != widget.uid) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(giftCapsuleRepositoryProvider)
          .revokeInvitation(
            capsuleId: widget.invitation.capsuleId,
            invitationId: widget.invitation.id,
          );
      if (!mounted || ref.read(authStateProvider).value?.uid != widget.uid) {
        return;
      }
      ref.invalidate(sentGiftInvitationsProvider);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.giftRevokedSuccess)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(giftFailureText(error, strings))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recipientUid = widget.invitation.recipientUid;
    final recipient = recipientUid == null
        ? null
        : ref
              .watch(giftPublicProfileByUidProvider((widget.uid, recipientUid)))
              .asData
              ?.value;
    final recipientText = recipient == null
        ? strings.giftSenderFallback
        : recipient.displayName.isEmpty
        ? '@${recipient.handle}'
        : '${recipient.displayName} · @${recipient.handle}';
    final locale = Localizations.localeOf(context).toString();
    final sentDate = DateFormat.yMMMd(locale)
        .add_jm()
        .format(widget.invitation.createdAt.toLocal());
    final unlockDate = DateFormat.yMMMd(locale)
        .add_jm()
        .format(widget.capsule.unlockAt.toLocal());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.card_giftcard_rounded, color: scheme.secondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.capsule.previewTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (recipientUid != null) Text('${strings.giftTo}: $recipientText'),
            if (widget.invitation.channel == GiftInvitationChannel.link)
              Text(
                strings.giftLinkChannel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.secondary,
                ),
              ),
            Text(sentDate, style: theme.textTheme.bodySmall),
            Text(
              '${strings.giftOpenOn}: $unlockDate',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  giftInvitationStatusIcon(widget.invitation.status),
                  size: 16,
                  color: scheme.secondary,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    widget.invitation.channel == GiftInvitationChannel.link &&
                            recipientUid == null &&
                            widget.invitation.status ==
                                GiftInvitationStatus.pending
                        ? strings.giftAwaitingClaim
                        : giftInvitationStatusLabel(
                            widget.invitation.status,
                            strings,
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.secondary,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.invitation.status == GiftInvitationStatus.pending ||
                widget.invitation.status == GiftInvitationStatus.accepted) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                key: Key('gift_revoke_${widget.invitation.id}'),
                onPressed: _busy ? null : _revoke,
                child: Text(
                  widget.invitation.channel == GiftInvitationChannel.link
                      ? strings.giftRevokeLink
                      : strings.giftRevoke,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
