// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReportModelImpl _$$ReportModelImplFromJson(Map<String, dynamic> json) =>
    _$ReportModelImpl(
      id: json['id'] as String,
      employeeId: json['employeeId'] as String,
      date: DateTime.parse(json['date'] as String),
      type: $enumDecode(_$ReportTypeEnumMap, json['type']),
      content: json['content'] as Map<String, dynamic>,
      completedTasks: (json['completedTasks'] as num?)?.toInt() ?? 0,
      pendingTasks: (json['pendingTasks'] as num?)?.toInt() ?? 0,
      problemsReported: (json['problemsReported'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$ReportModelImplToJson(_$ReportModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'employeeId': instance.employeeId,
      'date': instance.date.toIso8601String(),
      'type': _$ReportTypeEnumMap[instance.type]!,
      'content': instance.content,
      'completedTasks': instance.completedTasks,
      'pendingTasks': instance.pendingTasks,
      'problemsReported': instance.problemsReported,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$ReportTypeEnumMap = {
  ReportType.daily: 'daily',
  ReportType.weekly: 'weekly',
  ReportType.monthly: 'monthly',
  ReportType.performance: 'performance',
};
