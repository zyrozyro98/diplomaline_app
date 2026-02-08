import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'lecture_link_model.freezed.dart';
part 'lecture_link_model.g.dart';

@freezed
class LectureLinkModel with _$LectureLinkModel {
  const factory LectureLinkModel({
    required String id,
    required String university,
    required String specialization,
    required String linkUrl,
    required String sentBy, // Staff ID
    required String sentByName, // Staff Name
    required DateTime createdAt,
    required LectureLinkStatus status,
    String? validationNote,
    String? validatedBy, // Staff ID
  }) = _LectureLinkModel;

  factory LectureLinkModel.fromJson(Map<String, dynamic> json) =>
      _$LectureLinkModelFromJson(json);

  factory LectureLinkModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LectureLinkModel.fromJson({
      ...data,
      'id': doc.id,
      'createdAt': (data['createdAt'] as Timestamp).toDate().toIso8601String(),
    });
  }
}
