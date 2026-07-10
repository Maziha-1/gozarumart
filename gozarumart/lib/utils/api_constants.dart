import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

class ApiConstants {
  static String get baseUrl {
    if (kIsWeb) {
      // Jika berjalan di Web Browser
      return 'http://127.0.0.1:8000/api';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      // Jika berjalan di Android Emulator
      return 'http://10.0.2.2:8000/api';
    } else {
      // iOS Simulator, Windows, atau perangkat lain
      return 'http://127.0.0.1:8000/api';
    }
  }
}
