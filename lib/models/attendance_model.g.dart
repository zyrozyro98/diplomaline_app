// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AttendanceModelImpl _$$AttendanceModelImplFromJson(
  Map<String, dynamic> json,
) => _$AttendanceModelImpl(
  id: json['id'] as String,
  studentId: json['studentId'] as String,
  employeeId: json['employeeId'] as String,
  date: DateTime.parse(json['date'] as String),
  status: $enumDecode(_$AttendanceStatusEnumMap, json['status']),
  imageUrl: json['imageUrl'] as String?,
  lectureLink: json['lectureLink'] as String?,
  notes: json['notes'] as String?,
  verified: json['verified'] as bool? ?? false,
  isCommunicated: json['isCommunicated'] as bool? ?? false,
  isViewed: json['isViewed'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$AttendanceModelImplToJson(
  _$AttendanceModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'studentId': instance.studentId,
  'employeeId': instance.employeeId,
  'date': instance.date.toIso8601String(),
  'status': _$AttendanceStatusEnumMap[instance.status]!,
  'imageUrl': instance.imageUrl,
  'lectureLink': instance.lectureLink,
  'notes': instance.notes,
  'verified': instance.verified,
  'isCommunicated': instance.isCommunicated,
  'isViewed': instance.isViewed,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$AttendanceStatusEnumMap = {
  AttendanceStatus.present: 'present',
  AttendanceStatus.absent: 'absent',
  AttendanceStatus.late: 'late',
};
