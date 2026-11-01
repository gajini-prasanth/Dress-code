class ViolationModel {
  final int id;
  final String violationCode;
  final int detectionRecordId;
  final int? studentId;
  final String studentName;
  final String studentRegisterNumber;
  final String violationType;
  final String severity;
  final String status;
  final DateTime createdAt;
  final String originalImagePath;
  final String? annotatedImagePath;

  ViolationModel({
    required this.id,
    required this.violationCode,
    required this.detectionRecordId,
    this.studentId,
    required this.studentName,
    required this.studentRegisterNumber,
    required this.violationType,
    required this.severity,
    required this.status,
    required this.createdAt,
    required this.originalImagePath,
    this.annotatedImagePath,
  });

  factory ViolationModel.fromJson(Map<String, dynamic> json) {
    return ViolationModel(
      id: json['id'] ?? 0,
      violationCode: json['violationCode'] ?? '',
      detectionRecordId: json['detectionRecordId'] ?? 0,
      studentId: json['studentId'],
      studentName: json['studentName'] ?? 'Unknown Student',
      studentRegisterNumber: json['studentRegisterNumber'] ?? 'N/A',
      violationType: json['violationType'] ?? 'UNIFORM_NON_COMPLIANCE',
      severity: json['severity'] ?? 'MEDIUM',
      status: json['status'] ?? 'PENDING_REVIEW',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      originalImagePath: json['originalImagePath'] ?? '',
      annotatedImagePath: json['annotatedImagePath'],
    );
  }
}

