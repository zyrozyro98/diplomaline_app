import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'problem_model.freezed.dart';
part 'problem_model.g.dart';

@freezed
class ProblemModel with _$ProblemModel {
  const factory ProblemModel({
    required String id,
    String? studentId,
    required String reportedBy,
    @Default(false) bool isGroupAlert,
    required ProblemType type,
    required String description,
    required ProblemStatus status,
    String? assignedTo,
    required ProblemPriority priority,
    String? attachmentBase64,
    String? solution,
    String? solutionBase64,
    String? studentUniversity,
    String? studentSpecialization,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProblemModel;

  factory ProblemModel.fromJson(Map<String, dynamic> json) =>
      _$ProblemModelFromJson(json);

  factory ProblemModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final createdAtRaw = data['createdAt'];
    final updatedAtRaw = data['updatedAt'];

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.parse(raw);
      return DateTime.now();
    }

    return ProblemModel.fromJson({
      ...data,
      'id': doc.id,
      'studentId': data['studentId'],
      'createdAt': parseDate(createdAtRaw).toIso8601String(),
      'updatedAt': parseDate(updatedAtRaw).toIso8601String(),
    });
  }
}
