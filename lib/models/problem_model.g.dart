// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'problem_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProblemModelImpl _$$ProblemModelImplFromJson(Map<String, dynamic> json) =>
    _$ProblemModelImpl(
      id: json['id'] as String,
      studentId: json['studentId'] as String?,
      reportedBy: json['reportedBy'] as String,
      isGroupAlert: json['isGroupAlert'] as bool? ?? false,
      type: $enumDecode(_$ProblemTypeEnumMap, json['type']),
      description: json['description'] as String,
      status: $enumDecode(_$ProblemStatusEnumMap, json['status']),
      assignedTo: json['assignedTo'] as String?,
      priority: $enumDecode(_$ProblemPriorityEnumMap, json['priority']),
      attachmentBase64: json['attachmentBase64'] as String?,
      solution: json['solution'] as String?,
      solutionBase64: json['solutionBase64'] as String?,
      studentUniversity: json['studentUniversity'] as String?,
      studentSpecialization: json['studentSpecialization'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$ProblemModelImplToJson(_$ProblemModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'studentId': instance.studentId,
      'reportedBy': instance.reportedBy,
      'isGroupAlert': instance.isGroupAlert,
      'type': _$ProblemTypeEnumMap[instance.type]!,
      'description': instance.description,
      'status': _$ProblemStatusEnumMap[instance.status]!,
      'assignedTo': instance.assignedTo,
      'priority': _$ProblemPriorityEnumMap[instance.priority]!,
      'attachmentBase64': instance.attachmentBase64,
      'solution': instance.solution,
      'solutionBase64': instance.solutionBase64,
      'studentUniversity': instance.studentUniversity,
      'studentSpecialization': instance.studentSpecialization,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$ProblemTypeEnumMap = {
  ProblemType.attendance: 'attendance',
  ProblemType.homework: 'homework',
  ProblemType.quiz: 'quiz',
  ProblemType.exam: 'exam',
  ProblemType.platform: 'platform',
  ProblemType.payment: 'payment',
  ProblemType.dataCorrection: 'dataCorrection',
  ProblemType.withdrawnStudent: 'withdrawnStudent',
  ProblemType.incorrectCredentials: 'incorrectCredentials',
  ProblemType.lowAttendance: 'lowAttendance',
  ProblemType.noAttendanceToday: 'noAttendanceToday',
  ProblemType.missingGrade: 'missingGrade',
};

const _$ProblemStatusEnumMap = {
  ProblemStatus.open: 'open',
  ProblemStatus.inProgress: 'inProgress',
  ProblemStatus.resolved: 'resolved',
  ProblemStatus.closed: 'closed',
  ProblemStatus.rejected: 'rejected',
  ProblemStatus.withdrawn: 'withdrawn',
};

const _$ProblemPriorityEnumMap = {
  ProblemPriority.low: 'low',
  ProblemPriority.medium: 'medium',
  ProblemPriority.high: 'high',
};
