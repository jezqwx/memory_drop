import 'dart:convert';
import 'dart:math';

/// 24 random bytes = 192 bits; unpadded base64url = 32 URL-safe characters.
class GiftInviteTokenGenerator {
  const GiftInviteTokenGenerator();

  String generate() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
