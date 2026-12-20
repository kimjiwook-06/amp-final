import 'package:flutter/foundation.dart';

String get apiBase {
  const override = String.fromEnvironment('API_BASE');
  if (override.isNotEmpty) return override;
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:3000'
      : 'http://localhost:3000';
}
