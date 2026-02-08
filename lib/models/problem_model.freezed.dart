// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'problem_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ProblemModel _$ProblemModelFromJson(Map<String, dynamic> json) {
  return _ProblemModel.fromJson(json);
}

/// @nodoc
mixin _$ProblemModel {
  String get id => throw _privateConstructorUsedError;
  String? get studentId => throw _privateConstructorUsedError;
  String get reportedBy => throw _privateConstructorUsedError;
  bool get isGroupAlert => throw _privateConstructorUsedError;
  ProblemType get type => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  ProblemStatus get status => throw _privateConstructorUsedError;
  String? get assignedTo => throw _privateConstructorUsedError;
  ProblemPriority get priority => throw _privateConstructorUsedError;
  String? get attachmentBase64 => throw _privateConstructorUsedError;
  String? get solution => throw _privateConstructorUsedError;
  String? get solutionBase64 => throw _privateConstructorUsedError;
  String? get studentUniversity => throw _privateConstructorUsedError;
  String? get studentSpecialization => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ProblemModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ProblemModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ProblemModelCopyWith<ProblemModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProblemModelCopyWith<$Res> {
  factory $ProblemModelCopyWith(
    ProblemModel value,
    $Res Function(ProblemModel) then,
  ) = _$ProblemModelCopyWithImpl<$Res, ProblemModel>;
  @useResult
  $Res call({
    String id,
    String? studentId,
    String reportedBy,
    bool isGroupAlert,
    ProblemType type,
    String description,
    ProblemStatus status,
    String? assignedTo,
    ProblemPriority priority,
    String? attachmentBase64,
    String? solution,
    String? solutionBase64,
    String? studentUniversity,
    String? studentSpecialization,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$ProblemModelCopyWithImpl<$Res, $Val extends ProblemModel>
    implements $ProblemModelCopyWith<$Res> {
  _$ProblemModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ProblemModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? studentId = freezed,
    Object? reportedBy = null,
    Object? isGroupAlert = null,
    Object? type = null,
    Object? description = null,
    Object? status = null,
    Object? assignedTo = freezed,
    Object? priority = null,
    Object? attachmentBase64 = freezed,
    Object? solution = freezed,
    Object? solutionBase64 = freezed,
    Object? studentUniversity = freezed,
    Object? studentSpecialization = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            studentId: freezed == studentId
                ? _value.studentId
                : studentId // ignore: cast_nullable_to_non_nullable
                      as String?,
            reportedBy: null == reportedBy
                ? _value.reportedBy
                : reportedBy // ignore: cast_nullable_to_non_nullable
                      as String,
            isGroupAlert: null == isGroupAlert
                ? _value.isGroupAlert
                : isGroupAlert // ignore: cast_nullable_to_non_nullable
                      as bool,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as ProblemType,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as ProblemStatus,
            assignedTo: freezed == assignedTo
                ? _value.assignedTo
                : assignedTo // ignore: cast_nullable_to_non_nullable
                      as String?,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as ProblemPriority,
            attachmentBase64: freezed == attachmentBase64
                ? _value.attachmentBase64
                : attachmentBase64 // ignore: cast_nullable_to_non_nullable
                      as String?,
            solution: freezed == solution
                ? _value.solution
                : solution // ignore: cast_nullable_to_non_nullable
                      as String?,
            solutionBase64: freezed == solutionBase64
                ? _value.solutionBase64
                : solutionBase64 // ignore: cast_nullable_to_non_nullable
                      as String?,
            studentUniversity: freezed == studentUniversity
                ? _value.studentUniversity
                : studentUniversity // ignore: cast_nullable_to_non_nullable
                      as String?,
            studentSpecialization: freezed == studentSpecialization
                ? _value.studentSpecialization
                : studentSpecialization // ignore: cast_nullable_to_non_nullable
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
abstract class _$$ProblemModelImplCopyWith<$Res>
    implements $ProblemModelCopyWith<$Res> {
  factory _$$ProblemModelImplCopyWith(
    _$ProblemModelImpl value,
    $Res Function(_$ProblemModelImpl) then,
  ) = __$$ProblemModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String? studentId,
    String reportedBy,
    bool isGroupAlert,
    ProblemType type,
    String description,
    ProblemStatus status,
    String? assignedTo,
    ProblemPriority priority,
    String? attachmentBase64,
    String? solution,
    String? solutionBase64,
    String? studentUniversity,
    String? studentSpecialization,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$ProblemModelImplCopyWithImpl<$Res>
    extends _$ProblemModelCopyWithImpl<$Res, _$ProblemModelImpl>
    implements _$$ProblemModelImplCopyWith<$Res> {
  __$$ProblemModelImplCopyWithImpl(
    _$ProblemModelImpl _value,
    $Res Function(_$ProblemModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ProblemModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? studentId = freezed,
    Object? reportedBy = null,
    Object? isGroupAlert = null,
    Object? type = null,
    Object? description = null,
    Object? status = null,
    Object? assignedTo = freezed,
    Object? priority = null,
    Object? attachmentBase64 = freezed,
    Object? solution = freezed,
    Object? solutionBase64 = freezed,
    Object? studentUniversity = freezed,
    Object? studentSpecialization = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$ProblemModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        studentId: freezed == studentId
            ? _value.studentId
            : studentId // ignore: cast_nullable_to_non_nullable
                  as String?,
        reportedBy: null == reportedBy
            ? _value.reportedBy
            : reportedBy // ignore: cast_nullable_to_non_nullable
                  as String,
        isGroupAlert: null == isGroupAlert
            ? _value.isGroupAlert
            : isGroupAlert // ignore: cast_nullable_to_non_nullable
                  as bool,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as ProblemType,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as ProblemStatus,
        assignedTo: freezed == assignedTo
            ? _value.assignedTo
            : assignedTo // ignore: cast_nullable_to_non_nullable
                  as String?,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as ProblemPriority,
        attachmentBase64: freezed == attachmentBase64
            ? _value.attachmentBase64
            : attachmentBase64 // ignore: cast_nullable_to_non_nullable
                  as String?,
        solution: freezed == solution
            ? _value.solution
            : solution // ignore: cast_nullable_to_non_nullable
                  as String?,
        solutionBase64: freezed == solutionBase64
            ? _value.solutionBase64
            : solutionBase64 // ignore: cast_nullable_to_non_nullable
                  as String?,
        studentUniversity: freezed == studentUniversity
            ? _value.studentUniversity
            : studentUniversity // ignore: cast_nullable_to_non_nullable
                  as String?,
        studentSpecialization: freezed == studentSpecialization
            ? _value.studentSpecialization
            : studentSpecialization // ignore: cast_nullable_to_non_nullable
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
class _$ProblemModelImpl implements _ProblemModel {
  const _$ProblemModelImpl({
    required this.id,
    this.studentId,
    required this.reportedBy,
    this.isGroupAlert = false,
    required this.type,
    required this.description,
    required this.status,
    this.assignedTo,
    required this.priority,
    this.attachmentBase64,
    this.solution,
    this.solutionBase64,
    this.studentUniversity,
    this.studentSpecialization,
    required this.createdAt,
    required this.updatedAt,
  });

  factory _$ProblemModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProblemModelImplFromJson(json);

  @override
  final String id;
  @override
  final String? studentId;
  @override
  final String reportedBy;
  @override
  @JsonKey()
  final bool isGroupAlert;
  @override
  final ProblemType type;
  @override
  final String description;
  @override
  final ProblemStatus status;
  @override
  final String? assignedTo;
  @override
  final ProblemPriority priority;
  @override
  final String? attachmentBase64;
  @override
  final String? solution;
  @override
  final String? solutionBase64;
  @override
  final String? studentUniversity;
  @override
  final String? studentSpecialization;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'ProblemModel(id: $id, studentId: $studentId, reportedBy: $reportedBy, isGroupAlert: $isGroupAlert, type: $type, description: $description, status: $status, assignedTo: $assignedTo, priority: $priority, attachmentBase64: $attachmentBase64, solution: $solution, solutionBase64: $solutionBase64, studentUniversity: $studentUniversity, studentSpecialization: $studentSpecialization, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProblemModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.reportedBy, reportedBy) ||
                other.reportedBy == reportedBy) &&
            (identical(other.isGroupAlert, isGroupAlert) ||
                other.isGroupAlert == isGroupAlert) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.assignedTo, assignedTo) ||
                other.assignedTo == assignedTo) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.attachmentBase64, attachmentBase64) ||
                other.attachmentBase64 == attachmentBase64) &&
            (identical(other.solution, solution) ||
                other.solution == solution) &&
            (identical(other.solutionBase64, solutionBase64) ||
                other.solutionBase64 == solutionBase64) &&
            (identical(other.studentUniversity, studentUniversity) ||
                other.studentUniversity == studentUniversity) &&
            (identical(other.studentSpecialization, studentSpecialization) ||
                other.studentSpecialization == studentSpecialization) &&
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
    studentId,
    reportedBy,
    isGroupAlert,
    type,
    description,
    status,
    assignedTo,
    priority,
    attachmentBase64,
    solution,
    solutionBase64,
    studentUniversity,
    studentSpecialization,
    createdAt,
    updatedAt,
  );

  /// Create a copy of ProblemModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ProblemModelImplCopyWith<_$ProblemModelImpl> get copyWith =>
      __$$ProblemModelImplCopyWithImpl<_$ProblemModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProblemModelImplToJson(this);
  }
}

abstract class _ProblemModel implements ProblemModel {
  const factory _ProblemModel({
    required final String id,
    final String? studentId,
    required final String reportedBy,
    final bool isGroupAlert,
    required final ProblemType type,
    required final String description,
    required final ProblemStatus status,
    final String? assignedTo,
    required final ProblemPriority priority,
    final String? attachmentBase64,
    final String? solution,
    final String? solutionBase64,
    final String? studentUniversity,
    final String? studentSpecialization,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$ProblemModelImpl;

  factory _ProblemModel.fromJson(Map<String, dynamic> json) =
      _$ProblemModelImpl.fromJson;

  @override
  String get id;
  @override
  String? get studentId;
  @override
  String get reportedBy;
  @override
  bool get isGroupAlert;
  @override
  ProblemType get type;
  @override
  String get description;
  @override
  ProblemStatus get status;
  @override
  String? get assignedTo;
  @override
  ProblemPriority get priority;
  @override
  String? get attachmentBase64;
  @override
  String? get solution;
  @override
  String? get solutionBase64;
  @override
  String? get studentUniversity;
  @override
  String? get studentSpecialization;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of ProblemModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ProblemModelImplCopyWith<_$ProblemModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
