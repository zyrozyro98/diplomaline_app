// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      role: $enumDecode(_$UserRoleEnumMap, json['role']),
      university: json['university'] as String?,
      specialization: json['specialization'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: json['status'] as String? ?? 'active',
      baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 0.0,
      profileImage: json['profileImage'] as String?,
      fcmToken: json['fcmToken'] as String?,
      lastSeen: json['lastSeen'] == null
          ? null
          : DateTime.parse(json['lastSeen'] as String),
      hasCompletedOnboarding: json['hasCompletedOnboarding'] as bool? ?? false,
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'role': _$UserRoleEnumMap[instance.role]!,
      'university': instance.university,
      'specialization': instance.specialization,
      'createdAt': instance.createdAt.toIso8601String(),
      'status': instance.status,
      'baseSalary': instance.baseSalary,
      'profileImage': instance.profileImage,
      'fcmToken': instance.fcmToken,
      'lastSeen': instance.lastSeen?.toIso8601String(),
      'hasCompletedOnboarding': instance.hasCompletedOnboarding,
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.preparation: 'preparation',
  UserRole.communication: 'communication',
  UserRole.homework: 'homework',
  UserRole.exam: 'exam',
  UserRole.dataManagement: 'dataManagement',
  UserRole.accountant: 'accountant',
};
