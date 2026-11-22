import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';
import '../widgets/gift_failure_text.dart';

/// Copies only editable text from a personal memory into a new capsule form.
/// The source drop and its device-local photo are never moved or sent.
class GiftCapsulePrefill {
  const GiftCapsulePrefill({
    required this.title,
    required this.message,
    required this.hasLocalPhoto,
  });

  final String title;
  final String message;
  final bool hasLocalPhoto;
}

class CreateGiftCapsuleScreen extends ConsumerStatefulWidget {
  const CreateGiftCapsuleScreen({super.key, this.capsuleId, this.prefill});

  final String? capsuleId;
  final GiftCapsulePrefill? prefill;

  @override
  ConsumerState<CreateGiftCapsuleScreen> createState() =>
      _CreateGiftCapsuleScreenState();
}

class _CreateGiftCapsuleScreenState
    extends ConsumerState<CreateGiftCapsuleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _message = TextEditingController();
  DateTime? _openAtLocal;
  String? _draftId;
  String? _error;
  bool _busy = false;
  bool _loadingDraft = false;

  @override
  void initState() {
    super.initState();
    if (widget.capsuleId == null) {
      _title.text = widget.prefill?.title ?? '';
      _message.text = widget.prefill?.message ?? '';
    }
    _draftId = widget.capsuleId;
    if (_draftId != null) {
      _loadingDraft = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDraft());
    }
  }

  Future<void> _loadDraft() async {
    final strings = AppLocalizations.of(context)!;
    try {
      final repository = ref.read(giftCapsuleRepositoryProvider);
      final capsule = await repository.getCapsule(_draftId!);
      if (capsule.lifecycle != CapsuleLifecycle.draft ||
          capsule.ownerUid != ref.read(authStateProvider).value?.uid) {
        throw const PermissionDenied();
      }
      final content = await repository.getContent(capsule.id);
      if (!mounted) return;
      _title.text = capsule.previewTitle;
      _message.text = content.message;
      setState(() => _openAtLocal = capsule.unlockAt.toLocal());
    } on GiftFailure catch (failure) {
      if (mounted) setState(() => _error = giftFailureText(failure, strings));
    } catch (_) {
      if (mounted) setState(() => _error = strings.giftSaveError);
    } finally {
      if (mounted) setState(() => _loadingDraft = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _chooseDateTime() async {
    if (_busy) return;
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _openAtLocal ?? now.add(const Duration(days: 1)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _openAtLocal == null
          ? TimeOfDay.fromDateTime(now.add(const Duration(days: 1)))
          : TimeOfDay.fromDateTime(_openAtLocal!),
    );
    if (time == null || !mounted) return;
    setState(() {
      _openAtLocal = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _error = null;
    });
  }

  Future<void> _submit({required bool seal}) async {
    if (_busy || _loadingDraft) return;
    final strings = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    final openAt = _openAtLocal;
    if (openAt == null) {
      setState(() => _error = strings.giftDateRequired);
      return;
    }
    if (!openAt.isAfter(DateTime.now())) {
      setState(() => _error = strings.giftDateInvalid);
      return;
    }
    if (ref.read(authStateProvider).value?.uid == null) {
      setState(() => _error = strings.giftNotAuthenticated);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repository = ref.read(giftCapsuleRepositoryProvider);
      final draft = _draftId == null
          ? await repository.createDraftWithContent(
              previewTitle: _title.text.trim(),
              message: _message.text.trim(),
              unlockAt: openAt.toUtc(),
            )
          : await repository.updateDraftWithContent(
              capsuleId: _draftId!,
              previewTitle: _title.text.trim(),
              message: _message.text.trim(),
              unlockAt: openAt.toUtc(),
            );
      _draftId = draft.id;
      if (seal) await repository.sealCapsule(draft.id);
      if (!mounted) return;
      ref.invalidate(ownGiftCapsulesProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            seal ? strings.giftSealedSuccess : strings.giftDraftSaved,
          ),
        ),
      );
      context.go(seal ? '/gift-capsules/${draft.id}' : '/gift-capsules');
    } on GiftFailure catch (failure) {
      if (mounted) setState(() => _error = giftFailureText(failure, strings));
    } catch (_) {
      if (mounted) setState(() => _error = strings.giftSaveError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final auth = ref.watch(authStateProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final dateText = _openAtLocal == null
        ? strings.giftChooseDate
        : DateFormat.yMMMd(Localizations.localeOf(context).toString())
              .add_jm()
              .format(_openAtLocal!);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: auth.isLoading || _loadingDraft
            ? const Center(child: CircularProgressIndicator())
            : auth.value == null
            ? AuthRequiredView(message: strings.giftNotAuthenticated)
            : AdaptiveContent(
                maxWidth: 700,
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                key: const Key('gift_back'),
                                onPressed: () => context.go('/gift-capsules'),
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  strings.giftCreateTitle,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            strings.giftCreateSubtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          if (widget.prefill?.hasLocalPhoto ?? false) ...[
                            const SizedBox(height: 12),
                            Text(
                              strings.giftLocalPhotoNotShared,
                              key: const Key('gift_local_photo_notice'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          Text(
                            strings.giftPreviewTitle,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const Key('gift_title'),
                            controller: _title,
                            enabled: !_busy,
                            maxLength: 120,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              hintText: strings.giftPreviewHint,
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty) {
                                return strings.giftTitleRequired;
                              }
                              if (text.length > 120) {
                                return strings.giftTitleTooLong;
                              }
                              return null;
                            },
                          ),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.visibility_outlined,
                                    size: 19,
                                    color: scheme.secondary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      strings.giftPreviewNotice,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            strings.giftSecretMessage,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            key: const Key('gift_message'),
                            controller: _message,
                            enabled: !_busy,
                            minLines: 6,
                            maxLines: 9,
                            maxLength: 20000,
                            decoration: InputDecoration(
                              hintText: strings.giftMessageHint,
                              alignLabelWithHint: true,
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty) {
                                return strings.giftMessageRequired;
                              }
                              if (text.length > 20000) {
                                return strings.giftMessageTooLong;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          Text(
                            strings.giftOpenDate,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: InkWell(
                              key: const Key('gift_date'),
                              onTap: _busy ? null : _chooseDateTime,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusLarge,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 17,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_month_outlined,
                                      color: scheme.secondary,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(dateText)),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    color: scheme.secondary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      strings.giftLockNotice,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              key: const Key('gift_error'),
                              style: TextStyle(color: scheme.error),
                            ),
                          ],
                          const SizedBox(height: 24),
                          OutlinedButton(
                            key: const Key('gift_save_draft'),
                            onPressed: _busy
                                ? null
                                : () => _submit(seal: false),
                            child: Text(strings.giftSaveDraft),
                          ),
                          const SizedBox(height: 12),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppTheme.primary, AppTheme.secondary],
                              ),
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusMedium,
                              ),
                              boxShadow: dark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: AppTheme.primary.withValues(
                                          alpha: 0.15,
                                        ),
                                        blurRadius: 14,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                            ),
                            child: FilledButton(
                              key: const Key('gift_seal'),
                              onPressed: _busy
                                  ? null
                                  : () => _submit(seal: true),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                              ),
                              child: _busy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(strings.giftSeal),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
