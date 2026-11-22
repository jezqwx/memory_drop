import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The published Hosting site and Android-verified App Link host.
const giftHostingHost = 'memorydrop-abc69.web.app';
const giftHttpsLinksVerified = true;

final verifiedGiftHttpsLinksProvider = Provider<GiftHttpsLinks?>(
  (ref) => giftHttpsLinksVerified ? GiftHttpsLinks(giftHostingHost) : null,
);

class GiftHttpsLinks {
  GiftHttpsLinks(String host) : host = host.toLowerCase() {
    if (!RegExp(r'^[a-z0-9-]+(?:\.[a-z0-9-]+)+$').hasMatch(this.host)) {
      throw ArgumentError.value(host, 'host', 'Expected a verified HTTPS host');
    }
  }

  final String host;

  Uri forToken(String token) {
    if (!RegExp(r'^[A-Za-z0-9_-]{32}$').hasMatch(token)) {
      throw ArgumentError.value(token, 'token', 'Invalid invitation token');
    }
    return Uri.https(host, '/gift/claim/$token');
  }
}
