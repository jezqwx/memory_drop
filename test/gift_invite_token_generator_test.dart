import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/data/datasources/gift_invite_token_generator.dart';

void main() {
  test('generator produces unique URL-safe 192-bit tokens', () {
    const generator = GiftInviteTokenGenerator();
    final tokens = List.generate(100, (_) => generator.generate());
    expect(tokens.toSet().length, tokens.length);
    for (final token in tokens) {
      expect(token, matches(RegExp(r'^[A-Za-z0-9_-]{32}$')));
      expect(base64Url.decode(token).length, 24);
    }
  });
}
