import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@freezed
class TaskModel with _$TaskModel {
  const factory TaskModel({
    required String id,
    required String studentId,
    required String studentName, // Denormalized for dashboard display
    String? studentUniversity, // Denormalized for dashboard display
    String? studentSpecialization, // Denormalized for dashboard display
    required TaskType type,
    required String title,
    String? description,
    required DateTime deadline,
    String? assignedTo,
    required TaskStatus status,
    required TaskPriority priority,
    @Default([]) List<String> submittedFiles,
    @Default([]) List<String> solutionFiles,
    double? grade,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TaskModel;

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final deadlineRaw = data['deadline'];
    final createdAtRaw = data['createdAt'];
    final updatedAtRaw = data['updatedAt'];

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.parse(raw);
      return DateTime.now();
    }

    return TaskModel.fromJson({
      ...data,
      'id': doc.id,
      'deadline': parseDate(deadlineRaw).toIso8601String(),
      'createdAt': parseDate(createdAtRaw).toIso8601String(),
      'updatedAt': parseDate(updatedAtRaw).toIso8601String(),
    });
  }
}
