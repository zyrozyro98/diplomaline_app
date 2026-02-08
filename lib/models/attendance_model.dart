import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'attendance_model.freezed.dart';
part 'attendance_model.g.dart';

@freezed
class AttendanceModel with _$AttendanceModel {
  const factory AttendanceModel({
    required String id,
    required String studentId,
    required String employeeId,
    required DateTime date,
    required AttendanceStatus status,
    String? imageUrl,
    String? lectureLink,
    String? notes,
    @Default(false) bool verified,
    @Default(false) bool isCommunicated,
    @Default(false) bool isViewed,
    required DateTime createdAt,
  }) = _AttendanceModel;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceModelFromJson(json);

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final dateRaw = data['date'];
    final createdAtRaw = data['createdAt'];

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.parse(raw);
      return DateTime.now();
    }

    return AttendanceModel.fromJson({
      ...data,
      'id': doc.id,
      'date': parseDate(dateRaw).toIso8601String(),
      'createdAt': parseDate(createdAtRaw).toIso8601String(),
      'verified': data['verified'] ?? false,
      'isCommunicated': data['isCommunicated'] ?? false,
      'isViewed': data['isViewed'] ?? false,
    });
  }
}
