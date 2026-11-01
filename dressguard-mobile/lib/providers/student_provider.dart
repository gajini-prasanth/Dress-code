import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/student_model.dart';

class StudentProvider with ChangeNotifier {
  List<StudentModel> _students = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<StudentModel> get students => _students;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchStudents({String? query}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiClient().dio.get(
        AppConstants.studentsEndpoint,
        queryParameters: query != null && query.isNotEmpty ? {'query': query} : null,
      );

      if (response.data['success'] == true) {
        var items = response.data['data']['content'] as List? ?? [];
        _students = items.map((i) => StudentModel.fromJson(i)).toList();
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data?['message'] ?? 'Failed to load students';
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}

