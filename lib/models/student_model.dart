import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'student_model.freezed.dart';
part 'student_model.g.dart';

@freezed
class StudentModel with _$StudentModel {
  const factory StudentModel({
    required String id,
    required String name,
    required String phone,
    required String university,
    required String specialization,
    required String email,
    required String platformUsername,
    required String platformPassword,
    @Default(0.0) double balance,
    String? batch,
    required DateTime createdAt,
    required StudentStatus status,
    String? assignedEmployeeId,
    String? lectureLink,
    String? platformUrl,
  }) = _StudentModel;

  factory StudentModel.fromJson(Map<String, dynamic> json) =>
      _$StudentModelFromJson(json);

  factory StudentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final createdAtRaw = data['createdAt'];
    DateTime createdAt;
    if (createdAtRaw is Timestamp) {
      createdAt = createdAtRaw.toDate();
    } else if (createdAtRaw is String) {
      createdAt = DateTime.parse(createdAtRaw);
    } else {
      createdAt = DateTime.now();
    }

    return StudentModel.fromJson({
      ...data,
      'id': doc.id,
      'createdAt': createdAt.toIso8601String(),
    });
  }
}
