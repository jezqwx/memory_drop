import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/gift_capsule.dart';
import '../../domain/entities/gift_failure.dart';
import '../../domain/entities/gift_inbox_item.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/gift_capsule_providers.dart';
import '../widgets/gift_failure_text.dart';
import '../widgets/gift_invitation_status.dart';
import '../widgets/settings_page_layout.dart';

class GiftInvitationScreen extends ConsumerStatefulWidget {
  const GiftInvitationScreen({super.key, required this.invitationId});
  final String invitationId;

  @override
  ConsumerState<GiftInvitationScreen> createState() =>
      _GiftInvitationScreenState();
}

class _GiftInvitationScreenState extends ConsumerState<GiftInvitationScreen> {
  bool _busy = false;

  Future<void> _respond(GiftInboxItem item, {required bool accept}) async {
    if (_busy) return;
    final strings = AppLocalizations.of(context)!;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || item.invitation.recipientUid != uid) return;
    setState(() => _busy = true);
    try {
      final repository = ref.read(giftCapsuleRepositoryProvider);
      if (accept) {
        await repository.acceptInvitation(
          capsuleId: item.invitation.capsuleId,
          invitationId: item.invitation.id,
        );
        ref.invalidate(giftCapsuleProvider(item.invitation.capsuleId));
      } else {
        await repository.declineInvitation(
          capsuleId: item.invitation.capsuleId,
          invitationId: item.invitation.id,
        );
      }
      if (!mounted || ref.read(authStateProvider).value?.uid != uid) return;
      ref.invalidate(incomingGiftInvitationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accept ? strings.giftAcceptedSuccess : strings.giftDeclinedSuccess,
          ),
        ),
      );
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
    final uid = ref.watch(authStateProvider).value?.uid;
    final incoming = ref.watch(incomingGiftInvitationsProvider);
    return SettingsPageLayout(
      title: strings.giftInvitationTitle,
      children: [
        if (uid == null)
          Text(strings.giftNotAuthenticated)
        else
          incoming.when(
            skipLoadingOnRefresh: true,
            skipLoadingOnReload: false,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Column(
              children: [
                Text(giftFailureText(error, strings)),
                TextButton(
                  onPressed: () =>
                      ref.invalidate(incomingGiftInvitationsProvider),
                  child: Text(strings.retryAction),
                ),
              ],
            ),
            data: (items) {
              final matches = items.where(
                (item) =>
                    item.invitation.id == widget.invitationId &&
                    item.invitation.recipientUid == uid,
              );
              if (matches.isEmpty) return Text(strings.giftPermissionDenied);
              final item = matches.first;
              final invitation = item.invitation;
              final profile = ref
                  .watch(
                    giftPublicProfileByUidProvider((uid, invitation.ownerUid)),
                  )
                  .asData
                  ?.value;
              final sender = profile == null
                  ? strings.giftSenderFallback
                  : profile.displayName.isEmpty
                  ? '@${profile.handle}'
                  : '${profile.displayName} · @${profile.handle}';
              final date = DateFormat.yMMMd(
                Localizations.localeOf(context).toString(),
              ).add_jm().format(item.receivedAt.toLocal());
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (invitation.status != GiftInvitationStatus.accepted)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.card_giftcard_rounded,
                              color: theme.colorScheme.secondary,
                              size: 32,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              item.previewTitle,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text('${strings.giftFrom}: $sender'),
                            Text(date),
                            const SizedBox(height: 10),
                            Text(
                              '${strings.giftInvitationStatus}: '
                              '${giftInvitationStatusLabel(invitation.status, strings)}',
                            ),
                            const SizedBox(height: 10),
                            Text(strings.giftOpeningCondition),
                          ],
                        ),
                      ),
                    ),
                  if (invitation.status != GiftInvitationStatus.accepted)
                    const SizedBox(height: 18),
                  if (invitation.status == GiftInvitationStatus.pending) ...[
                    FilledButton(
                      key: const Key('gift_accept'),
                      onPressed: _busy
                          ? null
                          : () => _respond(item, accept: true),
                      child: Text(strings.giftAccept),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      key: const Key('gift_decline'),
                      onPressed: _busy
                          ? null
                          : () => _respond(item, accept: false),
                      child: Text(strings.giftDecline),
                    ),
                  ],
                  if (invitation.status == GiftInvitationStatus.accepted)
                    _AcceptedCapsule(
                      key: ValueKey('gift_opening_${uid}_${invitation.id}'),
                      capsuleId: invitation.capsuleId,
                      invitationId: invitation.id,
                      uid: uid,
                      sender: sender,
                    ),
                  if (invitation.status == GiftInvitationStatus.revoked)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Text(strings.giftInvitationRevoked),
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

class _AcceptedCapsule extends ConsumerWidget {
  const _AcceptedCapsule({
    super.key,
    required this.capsuleId,
    required this.invitationId,
    required this.uid,
    required this.sender,
  });
  final String capsuleId;
  final String invitationId;
  final String uid;
  final String sender;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context)!;
    final capsule = ref.watch(giftCapsuleProvider(capsuleId));
    return capsule.when(
      skipLoadingOnRefresh: false,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Text(giftFailureText(error, strings)),
      data: (item) {
        if (item.lifecycle != CapsuleLifecycle.sealed) {
          return Text(strings.giftPermissionDenied);
        }
        return _OpeningCard(
          key: ValueKey('opening_${uid}_$capsuleId'),
          capsule: item,
          invitationId: invitationId,
          uid: uid,
          sender: sender,
        );
      },
    );
  }
}

enum _OpeningPhase {
  checking,
  locked,
  available,
  opening,
  opened,
  offline,
  permissionDenied,
  revoked,
  notFound,
  error,
}

class _OpeningCard extends ConsumerStatefulWidget {
  const _OpeningCard({
    super.key,
    required this.capsule,
    required this.invitationId,
    required this.uid,
    required this.sender,
  });

  final GiftCapsule capsule;
  final String invitationId;
  final String uid;
  final String sender;

  @override
  ConsumerState<_OpeningCard> createState() => _OpeningCardState();
}

class _OpeningCardState extends ConsumerState<_OpeningCard>
    with WidgetsBindingObserver {
  Timer? _ticker;
  _OpeningPhase _phase = _OpeningPhase.checking;
  GiftCapsuleContent? _content;
  int _request = 0;
  bool _dueAttempted = false;
  bool _checkInFlight = false;
  bool _openInFlight = false;
  bool _pendingProbe = false;

  DateTime get _now => ref.read(giftClockProvider)().toUtc();
  bool get _sameUser =>
      mounted && ref.read(authStateProvider).value?.uid == widget.uid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _probe();
    });
  }

  @override
  void didUpdateWidget(covariant _OpeningCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid ||
        oldWidget.capsule.id != widget.capsule.id) {
      _request++;
      _content = null;
      _phase = _OpeningPhase.checking;
      _dueAttempted = false;
      _ticker?.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _probe();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.invalidate(incomingGiftInvitationsProvider);
      ref.invalidate(
        giftContentForUserProvider((widget.uid, widget.capsule.id)),
      );
      _request++;
      _dueAttempted = false;
      setState(() {
        _content = null;
        _phase = _OpeningPhase.checking;
      });
      _pendingProbe = true;
      _maybeRunPendingProbe();
    }
  }

  void _maybeRunPendingProbe() {
    if (!mounted || !_pendingProbe || _checkInFlight || _openInFlight) return;
    _pendingProbe = false;
    _probe();
  }

  void _startTicker() {
    _ticker?.cancel();
    if (_phase != _OpeningPhase.locked) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (!_now.isBefore(widget.capsule.unlockAt)) {
        if (!_dueAttempted) {
          _dueAttempted = true;
          _probe();
        }
      } else {
        setState(() {});
      }
    });
  }

  Future<_OpeningPhase> _deniedPhase() async {
    try {
      final invitation = await ref
          .read(giftCapsuleRepositoryProvider)
          .getInvitation(widget.capsule.id, widget.invitationId);
      if (invitation.status == GiftInvitationStatus.revoked) {
        return _OpeningPhase.revoked;
      }
    } catch (_) {
      // The content read is still denied; never reveal a cached payload.
    }
    return _now.isBefore(widget.capsule.unlockAt)
        ? _OpeningPhase.locked
        : _OpeningPhase.permissionDenied;
  }

  Future<void> _probe() async {
    if (!_sameUser) return;
    if (_checkInFlight || _openInFlight) {
      _pendingProbe = true;
      return;
    }
    _checkInFlight = true;
    final request = ++_request;
    _ticker?.cancel();
    setState(() {
      _content = null;
      _phase = _OpeningPhase.checking;
    });
    try {
      await ref
          .read(giftCapsuleRepositoryProvider)
          .checkContentAccess(widget.capsule.id);
      if (!_sameUser || request != _request) return;
      setState(() => _phase = _OpeningPhase.available);
    } catch (error) {
      if (!_sameUser || request != _request) return;
      _OpeningPhase result;
      if (error is NetworkUnavailable) {
        result = _OpeningPhase.offline;
      } else if (error is InvitationNotFound) {
        result = _OpeningPhase.notFound;
      } else if (error is InvitationRevoked) {
        result = _OpeningPhase.revoked;
      } else if (error is PermissionDenied || error is CapsuleLocked) {
        result = await _deniedPhase();
        if (!_sameUser || request != _request) return;
      } else {
        result = _OpeningPhase.error;
      }
      setState(() => _phase = result);
      _startTicker();
    } finally {
      _checkInFlight = false;
      _maybeRunPendingProbe();
    }
  }

  Future<void> _open() async {
    if (!_sameUser || _phase != _OpeningPhase.available) return;
    _openInFlight = true;
    final request = ++_request;
    setState(() => _phase = _OpeningPhase.opening);
    try {
      final content = await ref
          .read(giftCapsuleRepositoryProvider)
          .getContent(widget.capsule.id);
      if (!_sameUser || request != _request) return;
      setState(() {
        _content = content;
        _phase = _OpeningPhase.opened;
      });
    } catch (error) {
      if (!_sameUser || request != _request) return;
      final denied = error is PermissionDenied || error is CapsuleLocked
          ? await _deniedPhase()
          : null;
      if (!_sameUser || request != _request) return;
      setState(() {
        _content = null;
        _phase = error is NetworkUnavailable
            ? _OpeningPhase.offline
            : error is InvitationRevoked
            ? _OpeningPhase.revoked
            : error is InvitationNotFound
            ? _OpeningPhase.notFound
            : denied ?? _OpeningPhase.error;
      });
    } finally {
      _openInFlight = false;
      _maybeRunPendingProbe();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _request++;
    _content = null;
    super.dispose();
  }

  String _countdown(AppLocalizations strings) {
    final remaining = widget.capsule.unlockAt.difference(_now);
    if (remaining <= Duration.zero) return strings.giftCheckingAccess;
    if (remaining.inDays > 0) {
      return strings.giftCountdownDaysHours(
        remaining.inDays,
        remaining.inHours.remainder(24),
      );
    }
    if (remaining.inHours > 0) {
      return strings.giftCountdownHoursMinutes(
        remaining.inHours,
        remaining.inMinutes.remainder(60),
      );
    }
    return strings.giftCountdownMinutesSeconds(
      remaining.inMinutes,
      remaining.inSeconds.remainder(60),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMd(locale)
        .add_jm()
        .format(widget.capsule.unlockAt.toLocal());
    final created = DateFormat.yMMMd(locale)
        .add_jm()
        .format(widget.capsule.createdAt.toLocal());
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 550);
    final opened = _phase == _OpeningPhase.opened && _content != null;
    final available = _phase == _OpeningPhase.available;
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
                  opened || available
                      ? Icons.card_giftcard_rounded
                      : Icons.lock_outline_rounded,
                  key: const Key('gift_opening_icon'),
                  color: scheme.secondary,
                  size: 36,
                ),
                const SizedBox(height: 14),
                Text(
                  widget.capsule.previewTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text('${strings.giftFrom}: ${widget.sender}'),
                const SizedBox(height: 6),
                Text('${strings.giftOpenOn}: $date'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: duration,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.98, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: Card(
            key: ValueKey(_phase),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_phase == _OpeningPhase.locked) ...[
                    Text(
                      strings.giftLockedUntilDate,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(strings.giftWaitingMoment),
                    const SizedBox(height: 12),
                    Text(
                      _countdown(strings),
                      key: const Key('gift_countdown'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ] else if (available) ...[
                    Text(
                      strings.giftTimeHasCome,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const Key('gift_open_received'),
                      onPressed: _open,
                      icon: const Icon(Icons.lock_open_rounded),
                      label: Text(strings.giftOpenMemory),
                    ),
                  ] else if (opened) ...[
                    Text(
                      strings.giftMemoryOpened,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    SelectableText(
                      _content!.message,
                      key: const Key('gift_opened_message'),
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${strings.giftCreatedOn}: $created',
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      '${strings.giftOpenOn}: $date',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () => context.go('/gift-capsules/inbox'),
                      child: Text(strings.giftReturnReceived),
                    ),
                  ] else if (_phase == _OpeningPhase.checking ||
                      _phase == _OpeningPhase.opening) ...[
                    const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 10),
                    Text(
                      strings.giftCheckingAccess,
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    Text(switch (_phase) {
                      _OpeningPhase.offline => strings.giftOfflineOpening,
                      _OpeningPhase.revoked => strings.giftInvitationRevoked,
                      _OpeningPhase.notFound => strings.giftInvitationMissing,
                      _OpeningPhase.permissionDenied =>
                        strings.giftPermissionDenied,
                      _ => strings.giftSaveError,
                    }),
                    const SizedBox(height: 10),
                    TextButton(
                      key: const Key('gift_retry_opening'),
                      onPressed: _probe,
                      child: Text(strings.retryAction),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
