class DetectionItemModel {
  final String className;
  final double confidence;
  final String status;
  final List<double>? bbox;

  DetectionItemModel({
    required this.className,
    required this.confidence,
    required this.status,
    this.bbox,
  });

  factory DetectionItemModel.fromJson(Map<String, dynamic> json) {
    List<double>? bboxList;
    if (json['bboxX1'] != null && json['bboxY1'] != null) {
      bboxList = [
        (json['bboxX1'] as num).toDouble(),
        (json['bboxY1'] as num).toDouble(),
        (json['bboxX2'] as num).toDouble(),
        (json['bboxY2'] as num).toDouble(),
      ];
    }
    return DetectionItemModel(
      className: json['className'] ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] ?? 'UNKNOWN',
      bbox: bboxList,
    );
  }
}

class DetectionRecordModel {
  final int id;
  final String detectionCode;
  final int? studentId;
  final String studentName;
  final String studentRegisterNumber;
  final String originalImagePath;
  final String? annotatedImagePath;
  final String overallStatus;
  final double overallConfidence;
  final bool isDemoMode;
  final String? aiMessage;
  final DateTime createdAt;
  final List<DetectionItemModel> detections;

  DetectionRecordModel({
    required this.id,
    required this.detectionCode,
    this.studentId,
    required this.studentName,
    required this.studentRegisterNumber,
    required this.originalImagePath,
    this.annotatedImagePath,
    required this.overallStatus,
    required this.overallConfidence,
    required this.isDemoMode,
    this.aiMessage,
    required this.createdAt,
    required this.detections,
  });

  factory DetectionRecordModel.fromJson(Map<String, dynamic> json) {
    var rawList = json['detections'] as List? ?? [];
    List<DetectionItemModel> detections = rawList.map((i) => DetectionItemModel.fromJson(i)).toList();

    return DetectionRecordModel(
      id: json['id'] ?? 0,
      detectionCode: json['detectionCode'] ?? '',
      studentId: json['studentId'],
      studentName: json['studentName'] ?? 'Unknown / Unassigned',
      studentRegisterNumber: json['studentRegisterNumber'] ?? 'N/A',
      originalImagePath: json['originalImagePath'] ?? '',
      annotatedImagePath: json['annotatedImagePath'],
      overallStatus: json['overallStatus'] ?? 'PENDING',
      overallConfidence: (json['overallConfidence'] as num?)?.toDouble() ?? 0.0,
      isDemoMode: json['isDemoMode'] ?? false,
      aiMessage: json['aiMessage'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      detections: detections,
    );
  }
}

