// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TaskModelImpl _$$TaskModelImplFromJson(Map<String, dynamic> json) =>
    _$TaskModelImpl(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      studentUniversity: json['studentUniversity'] as String?,
      studentSpecialization: json['studentSpecialization'] as String?,
      type: $enumDecode(_$TaskTypeEnumMap, json['type']),
      title: json['title'] as String,
      description: json['description'] as String?,
      deadline: DateTime.parse(json['deadline'] as String),
      assignedTo: json['assignedTo'] as String?,
      status: $enumDecode(_$TaskStatusEnumMap, json['status']),
      priority: $enumDecode(_$TaskPriorityEnumMap, json['priority']),
      submittedFiles:
          (json['submittedFiles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      solutionFiles:
          (json['solutionFiles'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      grade: (json['grade'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$TaskModelImplToJson(_$TaskModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'studentId': instance.studentId,
      'studentName': instance.studentName,
      'studentUniversity': instance.studentUniversity,
      'studentSpecialization': instance.studentSpecialization,
      'type': _$TaskTypeEnumMap[instance.type]!,
      'title': instance.title,
      'description': instance.description,
      'deadline': instance.deadline.toIso8601String(),
      'assignedTo': instance.assignedTo,
      'status': _$TaskStatusEnumMap[instance.status]!,
      'priority': _$TaskPriorityEnumMap[instance.priority]!,
      'submittedFiles': instance.submittedFiles,
      'solutionFiles': instance.solutionFiles,
      'grade': instance.grade,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$TaskTypeEnumMap = {
  TaskType.homework: 'homework',
  TaskType.quiz: 'quiz',
  TaskType.exam: 'exam',
  TaskType.editStudent: 'editStudent',
  TaskType.deleteStudent: 'deleteStudent',
};

const _$TaskStatusEnumMap = {
  TaskStatus.pending: 'pending',
  TaskStatus.inProgress: 'inProgress',
  TaskStatus.completed: 'completed',
  TaskStatus.problem: 'problem',
};

const _$TaskPriorityEnumMap = {
  TaskPriority.low: 'low',
  TaskPriority.medium: 'medium',
  TaskPriority.high: 'high',
  TaskPriority.urgent: 'urgent',
};
