// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lecture_link_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LectureLinkModelImpl _$$LectureLinkModelImplFromJson(
  Map<String, dynamic> json,
) => _$LectureLinkModelImpl(
  id: json['id'] as String,
  university: json['university'] as String,
  specialization: json['specialization'] as String,
  linkUrl: json['linkUrl'] as String,
  sentBy: json['sentBy'] as String,
  sentByName: json['sentByName'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  status: $enumDecode(_$LectureLinkStatusEnumMap, json['status']),
  validationNote: json['validationNote'] as String?,
  validatedBy: json['validatedBy'] as String?,
);

Map<String, dynamic> _$$LectureLinkModelImplToJson(
  _$LectureLinkModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'university': instance.university,
  'specialization': instance.specialization,
  'linkUrl': instance.linkUrl,
  'sentBy': instance.sentBy,
  'sentByName': instance.sentByName,
  'createdAt': instance.createdAt.toIso8601String(),
  'status': _$LectureLinkStatusEnumMap[instance.status]!,
  'validationNote': instance.validationNote,
  'validatedBy': instance.validatedBy,
};

const _$LectureLinkStatusEnumMap = {
  LectureLinkStatus.pending: 'pending',
  LectureLinkStatus.approved: 'approved',
  LectureLinkStatus.broken: 'broken',
};
