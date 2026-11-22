sealed class GiftFailure implements Exception {
  const GiftFailure();
}

final class HandleAlreadyTaken extends GiftFailure {
  const HandleAlreadyTaken();
}

final class ProfileAlreadyExists extends GiftFailure {
  const ProfileAlreadyExists();
}

final class NotAuthenticated extends GiftFailure {
  const NotAuthenticated();
}

final class PermissionDenied extends GiftFailure {
  const PermissionDenied();
}

final class InvitationNotFound extends GiftFailure {
  const InvitationNotFound();
}

final class InvitationExpired extends GiftFailure {
  const InvitationExpired();
}

final class AlreadyClaimed extends GiftFailure {
  const AlreadyClaimed();
}

final class AlreadyAccepted extends GiftFailure {
  const AlreadyAccepted();
}

final class AlreadySent extends GiftFailure {
  const AlreadySent();
}

final class InvitationRevoked extends GiftFailure {
  const InvitationRevoked();
}

final class CapsuleLocked extends GiftFailure {
  const CapsuleLocked();
}

final class NetworkUnavailable extends GiftFailure {
  const NetworkUnavailable();
}

final class UnknownFailure extends GiftFailure {
  const UnknownFailure();
}
