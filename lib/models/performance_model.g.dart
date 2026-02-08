// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'performance_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PerformanceModelImpl _$$PerformanceModelImplFromJson(
  Map<String, dynamic> json,
) => _$PerformanceModelImpl(
  id: json['id'] as String,
  employeeId: json['employeeId'] as String,
  month: (json['month'] as num).toInt(),
  year: (json['year'] as num).toInt(),
  totalTasks: (json['totalTasks'] as num?)?.toInt() ?? 0,
  completedTasks: (json['completedTasks'] as num?)?.toInt() ?? 0,
  attendanceRate: (json['attendanceRate'] as num?)?.toDouble() ?? 0.0,
  problemResolutionRate:
      (json['problemResolutionRate'] as num?)?.toDouble() ?? 0.0,
  averageCompletionTime:
      (json['averageCompletionTime'] as num?)?.toDouble() ?? 0.0,
  rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
  notes: json['notes'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$PerformanceModelImplToJson(
  _$PerformanceModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'employeeId': instance.employeeId,
  'month': instance.month,
  'year': instance.year,
  'totalTasks': instance.totalTasks,
  'completedTasks': instance.completedTasks,
  'attendanceRate': instance.attendanceRate,
  'problemResolutionRate': instance.problemResolutionRate,
  'averageCompletionTime': instance.averageCompletionTime,
  'rating': instance.rating,
  'notes': instance.notes,
  'createdAt': instance.createdAt.toIso8601String(),
};
