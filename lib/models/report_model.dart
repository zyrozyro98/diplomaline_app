import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'report_model.freezed.dart';
part 'report_model.g.dart';

@freezed
class ReportModel with _$ReportModel {
  const factory ReportModel({
    required String id,
    required String employeeId,
    required DateTime date,
    required ReportType type,
    required Map<String, dynamic> content,
    @Default(0) int completedTasks,
    @Default(0) int pendingTasks,
    @Default(0) int problemsReported,
    required DateTime createdAt,
  }) = _ReportModel;

  factory ReportModel.fromJson(Map<String, dynamic> json) =>
      _$ReportModelFromJson(json);

  factory ReportModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final dateRaw = data['date'];
    final createdAtRaw = data['createdAt'];

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.parse(raw);
      return DateTime.now();
    }

    return ReportModel.fromJson({
      ...data,
      'id': doc.id,
      'date': parseDate(dateRaw).toIso8601String(),
      'createdAt': parseDate(createdAtRaw).toIso8601String(),
    });
  }
}
