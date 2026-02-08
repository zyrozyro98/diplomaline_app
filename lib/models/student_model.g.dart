// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StudentModelImpl _$$StudentModelImplFromJson(Map<String, dynamic> json) =>
    _$StudentModelImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      university: json['university'] as String,
      specialization: json['specialization'] as String,
      email: json['email'] as String,
      platformUsername: json['platformUsername'] as String,
      platformPassword: json['platformPassword'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      batch: json['batch'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: $enumDecode(_$StudentStatusEnumMap, json['status']),
      assignedEmployeeId: json['assignedEmployeeId'] as String?,
      lectureLink: json['lectureLink'] as String?,
      platformUrl: json['platformUrl'] as String?,
    );

Map<String, dynamic> _$$StudentModelImplToJson(_$StudentModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'university': instance.university,
      'specialization': instance.specialization,
      'email': instance.email,
      'platformUsername': instance.platformUsername,
      'platformPassword': instance.platformPassword,
      'balance': instance.balance,
      'batch': instance.batch,
      'createdAt': instance.createdAt.toIso8601String(),
      'status': _$StudentStatusEnumMap[instance.status]!,
      'assignedEmployeeId': instance.assignedEmployeeId,
      'lectureLink': instance.lectureLink,
      'platformUrl': instance.platformUrl,
    };

const _$StudentStatusEnumMap = {
  StudentStatus.active: 'active',
  StudentStatus.graduated: 'graduated',
  StudentStatus.suspended: 'suspended',
  StudentStatus.withdrawn: 'withdrawn',
};
