import 'package:flutter/services.dart';

class RiskSignalsChannel {
  static const _channel = MethodChannel('com.fintech.study/risk');

  static Future<Map<String, Object?>> getSignals() async {
    final result = await _channel.invokeMapMethod<String, Object?>(
      'getSignals',
    );

    return result ?? <String, Object?>{};
  }
}
