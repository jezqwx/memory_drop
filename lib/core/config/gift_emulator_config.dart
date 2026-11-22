import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Explicit debug-only Firebase Emulator configuration.
///
/// Normal and release builds always use the default production Firebase app.
class GiftEmulatorConfig {
  static const _requested = bool.fromEnvironment('GIFT_CAPSULES_EMULATOR');

  static bool get enabled => _requested && !kReleaseMode;

  static const host = String.fromEnvironment(
    'GIFT_EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );
  static const authPort = 9099;
  static const firestorePort = 8089;
  static const options = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:123456789:android:abcdef',
    messagingSenderId: '123456789',
    projectId: 'demo-memory-drop',
  );
}
