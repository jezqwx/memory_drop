import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/config/gift_https_links.dart';
import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_inbox_item.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/gift_failure_text.dart';
import '../widgets/gift_share_service.dart';
import '../widgets/settings_page_layout.dart';

class ShareGiftCapsuleScreen extends ConsumerStatefulWidget {
  const ShareGiftCapsuleScreen({super.key, required this.capsuleId});
  final String capsuleId;

  @override
  ConsumerState<ShareGiftCapsuleScreen> createState() =>
      _ShareGiftCapsuleScreenState();
}

class _ShareGiftCapsuleScreenState
    extends ConsumerState<ShareGiftCapsuleScreen> {
  CreatedGiftToken? _created;
  bool _busy = false;
  String? _lastUid;
  static const _share = GiftShareService();

  Future<void> _create() async {
    if (_busy) return;
    final strings = AppLocalizations.of(context)!;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final token = await ref
          .read(giftCapsuleRepositoryProvider)
          .createOneTimeInvitation(capsuleId: widget.capsuleId);
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      setState(() => _created = token);
      ref.invalidate(sentGiftInvitationsProvider);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(giftFailureText(error, strings))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyCode() async {
    final token = _created?.token;
    if (token == null) return;
    final strings = AppLocalizations.of(context)!;
    await _share.copy(token);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.giftCopied)));
    }
  }

  Future<void> _copyLink(Uri link) async {
    await _share.copy(link.toString());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.giftCopied)),
      );
    }
  }

  Future<void> _sendCode() async {
    final token = _created?.token;
    if (token == null) return;
    final strings = AppLocalizations.of(context)!;
    try {
      await _share.share('${strings.giftShareInstructions}\n$token');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.giftShareFailed)));
      }
    }
  }

  Future<void> _sendLink(Uri link) async {
    try {
      await _share.share(link.toString());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.giftShareFailed),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final uid = ref.watch(authStateProvider).value?.uid;
    final links = ref.watch(verifiedGiftHttpsLinksProvider);
    if (_lastUid != uid) {
      _lastUid = uid;
      _created = null;
    }
    final capsule = ref.watch(giftCapsuleProvider(widget.capsuleId));
    return SettingsPageLayout(
      title: strings.giftShareTitle,
      children: [
        Text(strings.giftShareDescription),
        const SizedBox(height: 18),
        if (uid == null)
          Text(strings.giftNotAuthenticated)
        else
          capsule.when(
            skipLoadingOnRefresh: false,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text(giftFailureText(error, strings)),
            data: (item) {
              if (item.ownerUid != uid ||
                  item.lifecycle != CapsuleLifecycle.sealed) {
                return Text(strings.giftPermissionDenied);
              }
              final link = _created == null
                  ? null
                  : links?.forToken(_created!.token);
              final openDate = DateFormat.yMMMd(
                Localizations.localeOf(context).toString(),
              ).add_jm().format(item.unlockAt.toLocal());
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.card_giftcard_rounded,
                            color: theme.colorScheme.secondary,
                            size: 30,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.previewTitle,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text('${strings.giftOpenOn}: $openDate'),
                          Text(strings.giftSealed),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    key: const Key('gift_share_account'),
                    onPressed: () => context.push(
                      '/gift-capsules/${widget.capsuleId}/recipient',
                    ),
                    icon: const Icon(Icons.person_search_rounded),
                    label: Text(strings.giftViaAccount),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            strings.giftViaLinkCode,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(strings.giftLinkNotice),
                          const SizedBox(height: 12),
                          if (_created == null)
                            FilledButton.icon(
                              key: const Key('gift_create_link'),
                              onPressed: _busy ? null : _create,
                              icon: _busy
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add_link_rounded),
                              label: Text(strings.giftCreateInvitation),
                            )
                          else ...[
                            Text(
                              strings.giftPending,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            Text(
                              '${strings.giftTokenExpires}: '
                              '${DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_jm().format(_created!.expiresAt.toLocal())}',
                            ),
                            const SizedBox(height: 10),
                            if (link != null) ...[
                              Text(link.toString()),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                key: const Key('gift_copy_link'),
                                onPressed: () => _copyLink(link),
                                icon: const Icon(Icons.link_rounded),
                                label: Text(strings.giftCopyLink),
                              ),
                              FilledButton.icon(
                                key: const Key('gift_share_link'),
                                onPressed: () => _sendLink(link),
                                icon: const Icon(Icons.share_rounded),
                                label: Text(strings.giftShareLinkAction),
                              ),
                            ],
                            OutlinedButton.icon(
                              key: const Key('gift_copy_code'),
                              onPressed: _copyCode,
                              icon: const Icon(Icons.copy_rounded),
                              label: Text(strings.giftCopyCode),
                            ),
                            if (link == null) ...[
                              FilledButton.icon(
                                key: const Key('gift_share_code'),
                                onPressed: _sendCode,
                                icon: const Icon(Icons.share_rounded),
                                label: Text(strings.giftShareAction),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.giftLinkUnavailable,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}
