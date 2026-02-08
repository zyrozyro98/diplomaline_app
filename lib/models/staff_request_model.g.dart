// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StaffRequestModelImpl _$$StaffRequestModelImplFromJson(
  Map<String, dynamic> json,
) => _$StaffRequestModelImpl(
  id: json['id'] as String,
  requesterId: json['requesterId'] as String,
  requesterName: json['requesterName'] as String,
  requesterRole: $enumDecode(_$UserRoleEnumMap, json['requesterRole']),
  type: $enumDecode(_$RequestTypeEnumMap, json['type']),
  details: json['details'] as String,
  status: $enumDecode(_$RequestStatusEnumMap, json['status']),
  adminResponse: json['adminResponse'] as String?,
  assignedTo: json['assignedTo'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$$StaffRequestModelImplToJson(
  _$StaffRequestModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'requesterId': instance.requesterId,
  'requesterName': instance.requesterName,
  'requesterRole': _$UserRoleEnumMap[instance.requesterRole]!,
  'type': _$RequestTypeEnumMap[instance.type]!,
  'details': instance.details,
  'status': _$RequestStatusEnumMap[instance.status]!,
  'adminResponse': instance.adminResponse,
  'assignedTo': instance.assignedTo,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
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

const _$RequestTypeEnumMap = {
  RequestType.leave: 'leave',
  RequestType.advancePayment: 'advancePayment',
  RequestType.salaryIssue: 'salaryIssue',
  RequestType.technicalSupport: 'technicalSupport',
  RequestType.supplies: 'supplies',
  RequestType.other: 'other',
};

const _$RequestStatusEnumMap = {
  RequestStatus.pending: 'pending',
  RequestStatus.approved: 'approved',
  RequestStatus.rejected: 'rejected',
  RequestStatus.inProgress: 'inProgress',
};
