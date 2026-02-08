import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'performance_model.freezed.dart';
part 'performance_model.g.dart';

@freezed
class PerformanceModel with _$PerformanceModel {
  const factory PerformanceModel({
    required String id,
    required String employeeId,
    required int month,
    required int year,
    @Default(0) int totalTasks,
    @Default(0) int completedTasks,
    @Default(0.0) double attendanceRate,
    @Default(0.0) double problemResolutionRate,
    @Default(0.0) double averageCompletionTime,
    @Default(0.0) double rating,
    String? notes,
    required DateTime createdAt,
  }) = _PerformanceModel;

  factory PerformanceModel.fromJson(Map<String, dynamic> json) =>
      _$PerformanceModelFromJson(json);

  factory PerformanceModel.fromFirestore(DocumentSnapshot doc) {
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

    return PerformanceModel.fromJson({
      ...data,
      'id': doc.id,
      'createdAt': createdAt.toIso8601String(),
    });
  }
}
