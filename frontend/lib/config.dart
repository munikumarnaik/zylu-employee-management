import 'package:flutter/foundation.dart';

/// Override with `--dart-define=API_URL=http://192.168.1.10:8000/api`,
/// for example when running on a physical phone.
String get apiUrl {
  const override = String.fromEnvironment('API_URL');
  if (override.isNotEmpty) return override;

  // Inside the Android emulator, 10.0.2.2 is the host machine.
  final onAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  return onAndroid ? 'http://10.0.2.2:8000/api' : 'http://127.0.0.1:8000/api';
}
