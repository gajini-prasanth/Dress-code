import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/violation_model.dart';

class ViolationProvider with ChangeNotifier {
  List<ViolationModel> _violations = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ViolationModel> get violations => _violations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchViolations({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiClient().dio.get(
        AppConstants.violationsEndpoint,
        queryParameters: status != null ? {'status': status} : null,
      );

      if (response.data['success'] == true) {
        var items = response.data['data']['content'] as List? ?? [];
        _violations = items.map((i) => ViolationModel.fromJson(i)).toList();
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Failed to load violations';
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> reviewViolation(int violationId, String decision, String remarks) async {
    try {
      final response = await ApiClient().dio.put(
        '${AppConstants.violationsEndpoint}/$violationId/review',
        data: {
          'decision': decision,
          'staffRemarks': remarks,
        },
      );

      if (response.data['success'] == true) {
        await fetchViolations();
        return true;
      }
    } catch (e) {
      // Error handling
    }
    return false;
  }
}

