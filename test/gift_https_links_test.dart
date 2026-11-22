import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/core/config/gift_https_links.dart';

void main() {
  test('published verified Hosting site generates HTTPS invitations', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(giftHostingHost, 'memorydrop-abc69.web.app');
    expect(giftHttpsLinksVerified, isTrue);
    expect(
      container.read(verifiedGiftHttpsLinksProvider)?.host,
      giftHostingHost,
    );
  });

  test('verified host produces only the existing 32-character token path', () {
    final links = GiftHttpsLinks(giftHostingHost);
    final token = 'A' * 32;
    expect(
      links.forToken(token).toString(),
      'https://memorydrop-abc69.web.app/gift/claim/$token',
    );
    expect(() => links.forToken('short'), throwsArgumentError);
    expect(
      () => GiftHttpsLinks('http://gift.example.test'),
      throwsArgumentError,
    );
  });
}
