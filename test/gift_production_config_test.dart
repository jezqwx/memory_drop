import 'package:flutter_test/flutter_test.dart';
import 'package:memory_drop/core/config/gift_capsules_feature.dart';
import 'package:memory_drop/core/config/gift_emulator_config.dart';
import 'package:memory_drop/firebase_options.dart';

void main() {
  test('Gift Capsules use production Firebase by default', () {
    expect(GiftCapsulesFeature.enabled, isTrue);
    expect(GiftEmulatorConfig.enabled, isFalse);
    expect(DefaultFirebaseOptions.android.projectId, 'memorydrop-abc69');
  });
}
