import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/data/datasources/gift_firestore_paths.dart';
import 'package:memory_drop/domain/entities/gift_failure.dart';

void main() {
  test('handle normalization is exact and shared by create and lookup', () {
    expect(normalizeGiftHandle(' @Bekzat_01 '), 'bekzat_01');
    expect(normalizeGiftHandle('a_b'), 'a_b');
    expect(normalizeGiftHandle('aaaaaaaaaaaaaaaaaaaa'), 'aaaaaaaaaaaaaaaaaaaa');
    for (final invalid in [
      'ab',
      '1abc',
      '_abc',
      'a-b',
      'a.b',
      'a b',
      'aaaaaaaaaaaaaaaaaaaaa',
      'admin',
      'support',
      'memorydrop',
      'moderator',
      'system',
    ]) {
      expect(
        () => normalizeGiftHandle(invalid),
        throwsA(isA<UnknownFailure>()),
      );
    }
  });
}
