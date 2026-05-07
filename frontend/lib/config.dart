import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

// 10.0.2.2 maps to host's localhost from the Android emulator.
String get baseUrl {
  if (kIsWeb) return 'http://localhost:3000';
  if (Platform.isAndroid) return 'http://10.0.2.2:3000';
  return 'http://localhost:3000';
}
