import 'dart:io';

import 'package:flutter/foundation.dart';

/// Runtime configuration. Override with --dart-define when needed.
class AppConfig {
  static const String mapsApiKey = String.fromEnvironment(
    'MAPS_API_KEY',
    defaultValue: 'AIzaSyB448V9sGfCVtsNidzSB7SQ85DZ4vDrlwI',
  );
  static const String apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (apiBaseUrlOverride.isNotEmpty) return apiBaseUrlOverride;
    if (!kIsWeb && Platform.isAndroid) return 'http://10.0.2.2:8088';
    return 'http://127.0.0.1:8088';
  }

  static bool get hasMapsKey => mapsApiKey.isNotEmpty;
}
