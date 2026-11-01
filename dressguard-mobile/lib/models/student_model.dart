class StudentModel {
  final int id;
  final String studentId;
  final String registerNumber;
  final String fullName;
  final String className;
  final String department;
  final String section;
  final String? profileImage;
  final String status;

  StudentModel({
    required this.id,
    required this.studentId,
    required this.registerNumber,
    required this.fullName,
    required this.className,
    required this.department,
    required this.section,
    this.profileImage,
    required this.status,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] ?? 0,
      studentId: json['studentId'] ?? '',
      registerNumber: json['registerNumber'] ?? '',
      fullName: json['fullName'] ?? '',
      className: json['className'] ?? '',
      department: json['department'] ?? '',
      section: json['section'] ?? '',
      profileImage: json['profileImage'],
      status: json['status'] ?? 'ACTIVE',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudentModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
