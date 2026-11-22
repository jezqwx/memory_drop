import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Gift Capsules are part of the production Memory Drop application.
class GiftCapsulesFeature {
  static const enabled = true;
}

final giftCapsulesEnabledProvider = Provider<bool>(
  (ref) => GiftCapsulesFeature.enabled,
);
