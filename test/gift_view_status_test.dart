import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/domain/entities/gift_failure.dart';
import 'package:memory_drop/presentation/providers/gift_capsule_providers.dart';

void main() {
  test('view status classifies empty, available, locked and offline', () {
    expect(
      giftViewStatus(const AsyncLoading<List<int>>()),
      GiftViewStatus.loading,
    );
    expect(
      giftViewStatus(
        const AsyncData(<int>[]),
        isEmpty: (items) => items.isEmpty,
      ),
      GiftViewStatus.empty,
    );
    expect(
      giftViewStatus(const AsyncData('text'), content: true),
      GiftViewStatus.capsuleAvailable,
    );
    expect(
      giftViewStatus(
        AsyncError<String>(const CapsuleLocked(), StackTrace.empty),
      ),
      GiftViewStatus.capsuleLocked,
    );
    expect(
      giftViewStatus(
        AsyncError<String>(const NetworkUnavailable(), StackTrace.empty),
      ),
      GiftViewStatus.offline,
    );
  });
}
