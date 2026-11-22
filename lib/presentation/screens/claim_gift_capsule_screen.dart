import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/gift_failure_text.dart';
import '../widgets/settings_page_layout.dart';

class ClaimGiftCapsuleScreen extends ConsumerStatefulWidget {
  const ClaimGiftCapsuleScreen({super.key, this.initialToken});
  final String? initialToken;

  @override
  ConsumerState<ClaimGiftCapsuleScreen> createState() =>
      _ClaimGiftCapsuleScreenState();
}

class _ClaimGiftCapsuleScreenState
    extends ConsumerState<ClaimGiftCapsuleScreen> {
  final _controller = TextEditingController();
  InviteToken? _preview;
  String? _previewError;
  bool _busy = false;
  String? _lastUid;
  String? _initialLookupUid;

  @override
  void initState() {
    super.initState();
    if (widget.initialToken != null) {
      _controller.text = widget.initialToken!;
    }
  }

  @override
  void didUpdateWidget(covariant ClaimGiftCapsuleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialToken != oldWidget.initialToken) {
      _controller.text = widget.initialToken ?? '';
      _preview = null;
      _previewError = null;
      _initialLookupUid = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    if (_busy) return;
    final strings = AppLocalizations.of(context)!;
    final token = _controller.text.trim();
    if (!RegExp(r'^[A-Za-z0-9_-]{32}$').hasMatch(token)) {
      setState(() {
        _preview = null;
        _previewError = strings.giftCodeInvalid;
      });
      return;
    }
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    setState(() {
      _busy = true;
      _preview = null;
      _previewError = null;
    });
    try {
      final preview = await ref
          .read(giftCapsuleRepositoryProvider)
          .getTokenPreview(token);
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      setState(() => _preview = preview);
    } catch (error) {
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      setState(() => _previewError = _failure(error, strings));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _failure(Object error, AppLocalizations strings) => switch (error) {
    InvitationNotFound() => strings.giftCodeInvalid,
    AlreadyClaimed() => strings.giftAlreadyClaimed,
    _ => giftFailureText(error, strings),
  };

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || data?.text == null) return;
    setState(() {
      _controller.text = data!.text!.trim();
      _preview = null;
      _previewError = null;
    });
  }

  Future<void> _claim() async {
    if (_busy || _preview == null) return;
    final strings = AppLocalizations.of(context)!;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.giftReceiveCapsule),
        content: Text(strings.giftClaimConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.giftCancelAction),
          ),
          FilledButton(
            key: const Key('gift_confirm_claim'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.giftReceiveCapsule),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !mounted ||
        ref.read(authStateProvider).value?.uid != uid) {
      return;
    }
    setState(() => _busy = true);
    GiftInvitation? claimed;
    try {
      final repository = ref.read(giftCapsuleRepositoryProvider);
      final invitation = await repository.claimToken(_preview!.id);
      claimed = invitation;
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      _controller.clear();
      _preview = null;
      ref.invalidate(incomingGiftInvitationsProvider);
      // Claim and acceptance are separate protected transactions. If the
      // second fails, the pending invitation remains in Received.
      await repository.acceptInvitation(
        capsuleId: invitation.capsuleId,
        invitationId: invitation.id,
      );
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      ref.invalidate(incomingGiftInvitationsProvider);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.giftClaimedSuccess)));
      context.go('/gift-capsules/inbox/${invitation.id}');
    } catch (error) {
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      if (claimed != null) {
        ref.invalidate(incomingGiftInvitationsProvider);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_failure(error, strings))));
        context.go('/gift-capsules/inbox/${claimed.id}');
        return;
      }
      setState(() => _previewError = _failure(error, strings));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final uid = ref.watch(authStateProvider).value?.uid;
    if (_lastUid != uid) {
      if (_lastUid != null) {
        _controller.clear();
        _preview = null;
        _previewError = null;
      }
      _lastUid = uid;
    }
    if (uid != null &&
        widget.initialToken != null &&
        _initialLookupUid != uid) {
      _initialLookupUid = uid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(authStateProvider).value?.uid == uid) {
          _lookup();
        }
      });
    }
    final owner = _preview == null || uid == null
        ? null
        : ref
              .watch(giftPublicProfileByUidProvider((uid, _preview!.ownerUid)))
              .asData
              ?.value;
    final sender = owner == null
        ? strings.giftSenderFallback
        : owner.displayName.isEmpty
        ? '@${owner.handle}'
        : '${owner.displayName} · @${owner.handle}';
    return SettingsPageLayout(
      title: strings.giftClaimMemory,
      children: [
        TextField(
          key: const Key('gift_code_field'),
          controller: _controller,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          decoration: InputDecoration(
            labelText: strings.giftPasteCode,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {
            _preview = null;
            _previewError = null;
          }),
        ),
        const SizedBox(height: 8),
        Text(strings.giftClaimManualHint, style: theme.textTheme.bodySmall),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              key: const Key('gift_paste_code'),
              onPressed: _busy ? null : _paste,
              icon: const Icon(Icons.content_paste_rounded),
              label: Text(strings.giftPaste),
            ),
            TextButton.icon(
              key: const Key('gift_clear_code'),
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _controller.clear();
                      _preview = null;
                      _previewError = null;
                    }),
              icon: const Icon(Icons.close_rounded),
              label: Text(strings.giftClear),
            ),
          ],
        ),
        FilledButton(
          key: const Key('gift_lookup_code'),
          onPressed: _busy ? null : _lookup,
          child: Text(strings.giftContinue),
        ),
        if (_busy) ...[
          const SizedBox(height: 18),
          const Center(child: CircularProgressIndicator()),
        ],
        if (_previewError != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(_previewError!),
                  TextButton(
                    onPressed: _busy ? null : _lookup,
                    child: Text(strings.retryAction),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (_preview != null) ...[
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.card_giftcard_rounded,
                    color: theme.colorScheme.secondary,
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Text(strings.giftPreview, style: theme.textTheme.titleMedium),
                  Text(
                    _preview!.previewTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  Text('${strings.giftFrom}: $sender'),
                  Text(strings.giftOpeningCondition),
                  Text(
                    '${strings.giftTokenExpires}: '
                    '${DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_jm().format(_preview!.expiresAt.toLocal())}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(strings.giftLinkNotice, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('gift_claim'),
            onPressed: _busy ? null : _claim,
            icon: const Icon(Icons.card_giftcard_rounded),
            label: Text(strings.giftReceiveCapsule),
          ),
        ],
      ],
    );
  }
}
