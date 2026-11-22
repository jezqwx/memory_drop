import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/datasources/gift_firestore_paths.dart';
import '../../domain/entities/gift_failure.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/settings_page_layout.dart';

class GiftRecipientSelectionScreen extends ConsumerStatefulWidget {
  const GiftRecipientSelectionScreen({super.key, required this.capsuleId});
  final String capsuleId;

  @override
  ConsumerState<GiftRecipientSelectionScreen> createState() =>
      _GiftRecipientSelectionScreenState();
}

class _GiftRecipientSelectionScreenState
    extends ConsumerState<GiftRecipientSelectionScreen> {
  final _controller = TextEditingController();
  String? _searched;
  String? _validation;
  String? _lastUid;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    final strings = AppLocalizations.of(context)!;
    try {
      final handle = normalizeGiftHandle(_controller.text);
      setState(() {
        _searched = handle;
        _validation = null;
      });
    } on GiftFailure {
      setState(() {
        _searched = null;
        _validation = strings.idInvalid;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final uid = ref.watch(authStateProvider).value?.uid;
    if (_lastUid != uid) {
      _lastUid = uid;
      _searched = null;
      _validation = null;
      _controller.clear();
    }
    final searched = _searched;
    final result = uid == null || searched == null
        ? null
        : ref.watch(giftRecipientSearchProvider((uid, searched)));
    final scheme = Theme.of(context).colorScheme;
    return SettingsPageLayout(
      title: strings.findUser,
      children: [
        Text(
          strings.whoToSendMemory,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 18),
        TextField(
          key: const Key('gift_recipient_query'),
          controller: _controller,
          autocorrect: false,
          textCapitalization: TextCapitalization.none,
          decoration: InputDecoration(
            hintText: strings.enterMemoryDropId,
            prefixIcon: const Icon(Icons.alternate_email_rounded),
          ),
          onChanged: (_) => setState(() {
            _searched = null;
            _validation = null;
          }),
          onSubmitted: (_) => _search(),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('gift_recipient_search'),
          onPressed: uid == null ? null : _search,
          icon: const Icon(Icons.search_rounded),
          label: Text(strings.findUser),
        ),
        if (_validation != null) ...[
          const SizedBox(height: 12),
          Text(_validation!, style: TextStyle(color: scheme.error)),
        ],
        if (result != null) ...[
          const SizedBox(height: 20),
          result.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Column(
              children: [
                Text(
                  error is NetworkUnavailable
                      ? strings.noConnection
                      : strings.giftSaveError,
                ),
                TextButton(
                  onPressed: () => ref.invalidate(
                    giftRecipientSearchProvider((uid!, searched!)),
                  ),
                  child: Text(strings.retryAction),
                ),
              ],
            ),
            data: (profile) => profile == null
                ? Text(strings.userNotFound)
                : Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: scheme.primary.withValues(
                              alpha: 0.16,
                            ),
                            child: Text(
                              profile.displayName.isEmpty
                                  ? profile.handle[0].toUpperCase()
                                  : profile.displayName[0].toUpperCase(),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (profile.displayName.isNotEmpty)
                                  Text(
                                    profile.displayName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                Text(
                                  '@${profile.handle}',
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FilledButton(
                            key: const Key('gift_recipient_select'),
                            onPressed: profile.uid == uid
                                ? null
                                : () {
                                    ref
                                        .read(
                                          selectedGiftRecipientProvider((
                                            uid!,
                                            widget.capsuleId,
                                          )).notifier,
                                        )
                                        .select(profile);
                                    context.pop();
                                  },
                            child: Text(strings.selectRecipient),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}
