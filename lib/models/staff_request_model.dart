import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'staff_request_model.freezed.dart';
part 'staff_request_model.g.dart';

@freezed
class StaffRequestModel with _$StaffRequestModel {
  const factory StaffRequestModel({
    required String id,
    required String requesterId,
    required String requesterName,
    required UserRole requesterRole,
    required RequestType type,
    required String details,
    required RequestStatus status,
    String? adminResponse,
    String? assignedTo,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _StaffRequestModel;

  factory StaffRequestModel.fromJson(Map<String, dynamic> json) =>
      _$StaffRequestModelFromJson(json);

  factory StaffRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final createdAtRaw = data['createdAt'];
    final updatedAtRaw = data['updatedAt'];

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.parse(raw);
      return DateTime.now();
    }

    return StaffRequestModel.fromJson({
      ...data,
      'id': doc.id,
      'createdAt': parseDate(createdAtRaw).toIso8601String(),
      'updatedAt': parseDate(updatedAtRaw).toIso8601String(),
    });
  }
}
