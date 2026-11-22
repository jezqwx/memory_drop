import 'gift_capsule.dart';

enum GiftActor { owner, recipient }

/// Client-side contract for commands and UI affordances. Firestore Rules are
/// authoritative and independently enforce the same transitions.
abstract final class GiftStateTransitions {
  static bool capsule(
    CapsuleLifecycle from,
    CapsuleLifecycle to,
    GiftActor actor,
  ) =>
      actor == GiftActor.owner &&
      ((from == CapsuleLifecycle.draft && to == CapsuleLifecycle.sealed) ||
          (from == CapsuleLifecycle.sealed &&
              to == CapsuleLifecycle.cancelled));

  static bool invitation(
    GiftInvitationStatus from,
    GiftInvitationStatus to,
    GiftActor actor,
  ) =>
      (actor == GiftActor.recipient &&
          from == GiftInvitationStatus.pending &&
          (to == GiftInvitationStatus.accepted ||
              to == GiftInvitationStatus.declined)) ||
      (actor == GiftActor.owner &&
          (from == GiftInvitationStatus.pending ||
              from == GiftInvitationStatus.accepted) &&
          to == GiftInvitationStatus.revoked);

  static bool token(
    InviteTokenState from,
    InviteTokenState to,
    GiftActor actor,
  ) =>
      from == InviteTokenState.unused &&
      ((actor == GiftActor.recipient && to == InviteTokenState.claimed) ||
          (actor == GiftActor.owner &&
              (to == InviteTokenState.expired ||
                  to == InviteTokenState.revoked)));
}
