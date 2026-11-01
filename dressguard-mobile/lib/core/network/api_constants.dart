import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class AppConstants {
  // Dynamically determines host IP:
  // - Android emulator uses 10.0.2.2
  // - Windows desktop, Web, or iOS use localhost (127.0.0.1)
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:8080';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8080';
    } catch (_) {}
    return 'http://localhost:8080';
  }

  static String get aiServiceUrl {
    if (kIsWeb) return 'http://localhost:8000';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    } catch (_) {}
    return 'http://localhost:8000';
  }

  // API Endpoints
  static const String loginEndpoint = '/api/auth/login';
  static const String meEndpoint = '/api/auth/me';
  static const String studentsEndpoint = '/api/students';
  static const String detectionsEndpoint = '/api/detections';
  static const String violationsEndpoint = '/api/violations';
  static const String dashboardSummaryEndpoint = '/api/dashboard/summary';
  static const String dressCodeRulesEndpoint = '/api/dress-code/rules';
}
