import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String name,
    required String email,
    required String phone,
    required UserRole role,
    String? university,
    String? specialization,
    required DateTime createdAt,
    @Default('active') String status,
    @Default(0.0) double baseSalary,
    String? profileImage,
    String? fcmToken,
    DateTime? lastSeen,
    @Default(false) bool hasCompletedOnboarding,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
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

    // Validate role
    String roleStr = data['role']?.toString() ?? 'preparation';
    try {
      // Check if role exists in enum
      UserRole.values.byName(roleStr);
    } catch (_) {
      roleStr = 'preparation';
    }

    return UserModel.fromJson({
      'name': 'Unknown',
      'email': '',
      'phone': '',
      'baseSalary': 0.0,
      ...data,
      'role': roleStr,
      'id': doc.id,
      'createdAt': createdAt.toIso8601String(),
    });
  }
}
