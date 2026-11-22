import 'package:flutter/services.dart';

/// Uses Android's system share sheet; no third party analytics receives tokens.
class GiftShareService {
  const GiftShareService();

  static const _channel = MethodChannel('memory_drop/share');

  Future<void> copy(String value) =>
      Clipboard.setData(ClipboardData(text: value));

  Future<void> share(String message) =>
      _channel.invokeMethod<void>('shareText', {'text': message});
}
