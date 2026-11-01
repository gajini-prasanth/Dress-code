import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'dart:typed_data';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/detection_model.dart';

class DetectionProvider with ChangeNotifier {
  bool _isAnalyzing = false;
  DetectionRecordModel? _currentResult;
  String? _errorMessage;
  List<DetectionRecordModel> _history = [];

  bool get isAnalyzing => _isAnalyzing;
  DetectionRecordModel? get currentResult => _currentResult;
  String? get errorMessage => _errorMessage;
  List<DetectionRecordModel> get history => _history;

  Future<bool> analyzeImageBytes(
    Uint8List imageBytes,
    String filename, {
    int? studentId,
    String? studentName,
    String? department,
    String? year,
  }) async {
    _isAnalyzing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      FormData formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(imageBytes, filename: filename),
        if (studentId != null) 'studentId': studentId,
        if (studentName != null && studentName.isNotEmpty) 'studentName': studentName,
        if (department != null && department.isNotEmpty) 'department': department,
        if (year != null && year.isNotEmpty) 'year': year,
      });

      final response = await ApiClient().dio.post(
        '${AppConstants.detectionsEndpoint}/analyze',
        data: formData,
      );

      if (response.data['success'] == true) {
        _currentResult = DetectionRecordModel.fromJson(response.data['data']);
        _isAnalyzing = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Detection failed';
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Failed to connect to backend/AI microservice';
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isAnalyzing = false;
    notifyListeners();
    return false;
  }

  Future<void> fetchHistory() async {
    try {
      final response = await ApiClient().dio.get(AppConstants.detectionsEndpoint);
      if (response.data['success'] == true) {
        var items = response.data['data']['content'] as List? ?? [];
        _history = items.map((i) => DetectionRecordModel.fromJson(i)).toList();
        notifyListeners();
      }
    } catch (e) {
      // Handle error gracefully
    }
  }
}
