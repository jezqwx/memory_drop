import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/datasources/gift_firestore_paths.dart';
import '../../domain/entities/gift_failure.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/settings_page_layout.dart';

class CreateMemoryDropIdScreen extends ConsumerStatefulWidget {
  const CreateMemoryDropIdScreen({super.key});

  @override
  ConsumerState<CreateMemoryDropIdScreen> createState() =>
      _CreateMemoryDropIdScreenState();
}

class _CreateMemoryDropIdScreenState
    extends ConsumerState<CreateMemoryDropIdScreen> {
  final _handle = TextEditingController();
  final _name = TextEditingController();
  Timer? _debounce;
  String? _candidate;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _handle.dispose();
    _name.dispose();
    super.dispose();
  }

  void _changed(String value) {
    _debounce?.cancel();
    setState(() {
      _candidate = null;
      _error = null;
    });
    try {
      final normalized = normalizeGiftHandle(value);
      _debounce = Timer(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _candidate = normalized);
      });
    } on GiftFailure {
      // The format hint remains visible until the input is valid.
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final strings = AppLocalizations.of(context)!;
    String normalized;
    try {
      normalized = normalizeGiftHandle(_handle.text);
    } on GiftFailure {
      setState(
        () => _error = isReservedGiftHandle(_handle.text)
            ? strings.idReserved
            : strings.idInvalid,
      );
      return;
    }
    if (_name.text.trim().length > 80) {
      setState(() => _error = strings.idCreateFailed);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(giftCapsuleRepositoryProvider)
          .createPublicProfile(handle: normalized, displayName: _name.text);
      if (!mounted) return;
      ref.invalidate(ownPublicProfileProvider);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.idCreated)));
      context.pop();
    } on HandleAlreadyTaken {
      if (mounted) setState(() => _error = strings.idAlreadyTaken);
    } on ProfileAlreadyExists {
      if (mounted) {
        ref.invalidate(ownPublicProfileProvider);
        context.pop();
      }
    } on NetworkUnavailable {
      if (mounted) setState(() => _error = strings.noConnection);
    } catch (_) {
      if (mounted) setState(() => _error = strings.idCreateFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final uid = ref.watch(authStateProvider).value?.uid;
    final candidate = _candidate;
    final available = uid == null || candidate == null
        ? null
        : ref.watch(giftHandleAvailableProvider((uid, candidate)));
    final muted = SettingsColors.muted(context);
    return SettingsPageLayout(
      title: strings.memoryDropId,
      children: [
        Text(
          strings.idSetupDescription,
          style: TextStyle(color: muted, height: 1.4),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('gift_id_handle'),
                  controller: _handle,
                  maxLength: 21,
                  buildCounter: (
                    context, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) => null,
                  autocorrect: false,
                  textCapitalization: TextCapitalization.none,
                  decoration: InputDecoration(
                    labelText: strings.yourUniqueId,
                    prefixText: '@',
                  ),
                  onChanged: _changed,
                ),
                Text(
                  strings.idFormatHint,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                if (available != null) ...[
                  const SizedBox(height: 8),
                  available.when(
                    loading: () => const LinearProgressIndicator(),
                    error: (_, _) => Row(
                      children: [
                        Expanded(child: Text(strings.noConnection)),
                        TextButton(
                          onPressed: () => ref.invalidate(
                            giftHandleAvailableProvider((uid!, candidate!)),
                          ),
                          child: Text(strings.retryAction),
                        ),
                      ],
                    ),
                    data: (value) => Text(
                      value ? strings.idAvailable : strings.idAlreadyTaken,
                      style: TextStyle(
                        color: value
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  key: const Key('gift_id_public_name'),
                  controller: _name,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: strings.publicNameOptional,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.idPublicNotice,
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('gift_id_create'),
          onPressed: uid == null || _saving || available?.value == false
              ? null
              : _save,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(strings.createMemoryDropId),
        ),
      ],
    );
  }
}
