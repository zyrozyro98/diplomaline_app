// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'staff_request_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

StaffRequestModel _$StaffRequestModelFromJson(Map<String, dynamic> json) {
  return _StaffRequestModel.fromJson(json);
}

/// @nodoc
mixin _$StaffRequestModel {
  String get id => throw _privateConstructorUsedError;
  String get requesterId => throw _privateConstructorUsedError;
  String get requesterName => throw _privateConstructorUsedError;
  UserRole get requesterRole => throw _privateConstructorUsedError;
  RequestType get type => throw _privateConstructorUsedError;
  String get details => throw _privateConstructorUsedError;
  RequestStatus get status => throw _privateConstructorUsedError;
  String? get adminResponse => throw _privateConstructorUsedError;
  String? get assignedTo => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this StaffRequestModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StaffRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StaffRequestModelCopyWith<StaffRequestModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StaffRequestModelCopyWith<$Res> {
  factory $StaffRequestModelCopyWith(
    StaffRequestModel value,
    $Res Function(StaffRequestModel) then,
  ) = _$StaffRequestModelCopyWithImpl<$Res, StaffRequestModel>;
  @useResult
  $Res call({
    String id,
    String requesterId,
    String requesterName,
    UserRole requesterRole,
    RequestType type,
    String details,
    RequestStatus status,
    String? adminResponse,
    String? assignedTo,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$StaffRequestModelCopyWithImpl<$Res, $Val extends StaffRequestModel>
    implements $StaffRequestModelCopyWith<$Res> {
  _$StaffRequestModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StaffRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? requesterId = null,
    Object? requesterName = null,
    Object? requesterRole = null,
    Object? type = null,
    Object? details = null,
    Object? status = null,
    Object? adminResponse = freezed,
    Object? assignedTo = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            requesterId: null == requesterId
                ? _value.requesterId
                : requesterId // ignore: cast_nullable_to_non_nullable
                      as String,
            requesterName: null == requesterName
                ? _value.requesterName
                : requesterName // ignore: cast_nullable_to_non_nullable
                      as String,
            requesterRole: null == requesterRole
                ? _value.requesterRole
                : requesterRole // ignore: cast_nullable_to_non_nullable
                      as UserRole,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as RequestType,
            details: null == details
                ? _value.details
                : details // ignore: cast_nullable_to_non_nullable
                      as String,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as RequestStatus,
            adminResponse: freezed == adminResponse
                ? _value.adminResponse
                : adminResponse // ignore: cast_nullable_to_non_nullable
                      as String?,
            assignedTo: freezed == assignedTo
                ? _value.assignedTo
                : assignedTo // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StaffRequestModelImplCopyWith<$Res>
    implements $StaffRequestModelCopyWith<$Res> {
  factory _$$StaffRequestModelImplCopyWith(
    _$StaffRequestModelImpl value,
    $Res Function(_$StaffRequestModelImpl) then,
  ) = __$$StaffRequestModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String requesterId,
    String requesterName,
    UserRole requesterRole,
    RequestType type,
    String details,
    RequestStatus status,
    String? adminResponse,
    String? assignedTo,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$StaffRequestModelImplCopyWithImpl<$Res>
    extends _$StaffRequestModelCopyWithImpl<$Res, _$StaffRequestModelImpl>
    implements _$$StaffRequestModelImplCopyWith<$Res> {
  __$$StaffRequestModelImplCopyWithImpl(
    _$StaffRequestModelImpl _value,
    $Res Function(_$StaffRequestModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StaffRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? requesterId = null,
    Object? requesterName = null,
    Object? requesterRole = null,
    Object? type = null,
    Object? details = null,
    Object? status = null,
    Object? adminResponse = freezed,
    Object? assignedTo = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$StaffRequestModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        requesterId: null == requesterId
            ? _value.requesterId
            : requesterId // ignore: cast_nullable_to_non_nullable
                  as String,
        requesterName: null == requesterName
            ? _value.requesterName
            : requesterName // ignore: cast_nullable_to_non_nullable
                  as String,
        requesterRole: null == requesterRole
            ? _value.requesterRole
            : requesterRole // ignore: cast_nullable_to_non_nullable
                  as UserRole,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as RequestType,
        details: null == details
            ? _value.details
            : details // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as RequestStatus,
        adminResponse: freezed == adminResponse
            ? _value.adminResponse
            : adminResponse // ignore: cast_nullable_to_non_nullable
                  as String?,
        assignedTo: freezed == assignedTo
            ? _value.assignedTo
            : assignedTo // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$StaffRequestModelImpl implements _StaffRequestModel {
  const _$StaffRequestModelImpl({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.requesterRole,
    required this.type,
    required this.details,
    required this.status,
    this.adminResponse,
    this.assignedTo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory _$StaffRequestModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$StaffRequestModelImplFromJson(json);

  @override
  final String id;
  @override
  final String requesterId;
  @override
  final String requesterName;
  @override
  final UserRole requesterRole;
  @override
  final RequestType type;
  @override
  final String details;
  @override
  final RequestStatus status;
  @override
  final String? adminResponse;
  @override
  final String? assignedTo;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'StaffRequestModel(id: $id, requesterId: $requesterId, requesterName: $requesterName, requesterRole: $requesterRole, type: $type, details: $details, status: $status, adminResponse: $adminResponse, assignedTo: $assignedTo, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StaffRequestModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.requesterId, requesterId) ||
                other.requesterId == requesterId) &&
            (identical(other.requesterName, requesterName) ||
                other.requesterName == requesterName) &&
            (identical(other.requesterRole, requesterRole) ||
                other.requesterRole == requesterRole) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.details, details) || other.details == details) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.adminResponse, adminResponse) ||
                other.adminResponse == adminResponse) &&
            (identical(other.assignedTo, assignedTo) ||
                other.assignedTo == assignedTo) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    requesterId,
    requesterName,
    requesterRole,
    type,
    details,
    status,
    adminResponse,
    assignedTo,
    createdAt,
    updatedAt,
  );

  /// Create a copy of StaffRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StaffRequestModelImplCopyWith<_$StaffRequestModelImpl> get copyWith =>
      __$$StaffRequestModelImplCopyWithImpl<_$StaffRequestModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$StaffRequestModelImplToJson(this);
  }
}

abstract class _StaffRequestModel implements StaffRequestModel {
  const factory _StaffRequestModel({
    required final String id,
    required final String requesterId,
    required final String requesterName,
    required final UserRole requesterRole,
    required final RequestType type,
    required final String details,
    required final RequestStatus status,
    final String? adminResponse,
    final String? assignedTo,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$StaffRequestModelImpl;

  factory _StaffRequestModel.fromJson(Map<String, dynamic> json) =
      _$StaffRequestModelImpl.fromJson;

  @override
  String get id;
  @override
  String get requesterId;
  @override
  String get requesterName;
  @override
  UserRole get requesterRole;
  @override
  RequestType get type;
  @override
  String get details;
  @override
  RequestStatus get status;
  @override
  String? get adminResponse;
  @override
  String? get assignedTo;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of StaffRequestModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StaffRequestModelImplCopyWith<_$StaffRequestModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
