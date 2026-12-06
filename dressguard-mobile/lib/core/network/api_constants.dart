import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class AppConstants {
  static const String _configuredApiUrl = String.fromEnvironment('API_BASE_URL');
  static const String _configuredAiUrl = String.fromEnvironment('AI_SERVICE_URL');

  static String get baseUrl {
    if (_configuredApiUrl.isNotEmpty) return _configuredApiUrl;
    if (kIsWeb) return 'http://localhost:8080';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8080';
    } catch (_) {}
    return 'http://localhost:8080';
  }

  static String get aiServiceUrl {
    if (_configuredAiUrl.isNotEmpty) return _configuredAiUrl;
    if (kIsWeb) return 'http://localhost:8000';
    try {
      if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    } catch (_) {}
    return 'http://localhost:8000';
  }

  static const String loginEndpoint = '/api/auth/login';
  static const String meEndpoint = '/api/auth/me';
  static const String studentsEndpoint = '/api/students';
  static const String detectionsEndpoint = '/api/detections';
  static const String violationsEndpoint = '/api/violations';
  static const String dashboardSummaryEndpoint = '/api/dashboard/summary';
  static const String dressCodeRulesEndpoint = '/api/dress-code/rules';
}
