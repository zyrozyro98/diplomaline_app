// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

TaskModel _$TaskModelFromJson(Map<String, dynamic> json) {
  return _TaskModel.fromJson(json);
}

/// @nodoc
mixin _$TaskModel {
  String get id => throw _privateConstructorUsedError;
  String get studentId => throw _privateConstructorUsedError;
  String get studentName =>
      throw _privateConstructorUsedError; // Denormalized for dashboard display
  String? get studentUniversity =>
      throw _privateConstructorUsedError; // Denormalized for dashboard display
  String? get studentSpecialization =>
      throw _privateConstructorUsedError; // Denormalized for dashboard display
  TaskType get type => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  DateTime get deadline => throw _privateConstructorUsedError;
  String? get assignedTo => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;
  List<String> get submittedFiles => throw _privateConstructorUsedError;
  List<String> get solutionFiles => throw _privateConstructorUsedError;
  double? get grade => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this TaskModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskModelCopyWith<TaskModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskModelCopyWith<$Res> {
  factory $TaskModelCopyWith(TaskModel value, $Res Function(TaskModel) then) =
      _$TaskModelCopyWithImpl<$Res, TaskModel>;
  @useResult
  $Res call({
    String id,
    String studentId,
    String studentName,
    String? studentUniversity,
    String? studentSpecialization,
    TaskType type,
    String title,
    String? description,
    DateTime deadline,
    String? assignedTo,
    TaskStatus status,
    TaskPriority priority,
    List<String> submittedFiles,
    List<String> solutionFiles,
    double? grade,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$TaskModelCopyWithImpl<$Res, $Val extends TaskModel>
    implements $TaskModelCopyWith<$Res> {
  _$TaskModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? studentId = null,
    Object? studentName = null,
    Object? studentUniversity = freezed,
    Object? studentSpecialization = freezed,
    Object? type = null,
    Object? title = null,
    Object? description = freezed,
    Object? deadline = null,
    Object? assignedTo = freezed,
    Object? status = null,
    Object? priority = null,
    Object? submittedFiles = null,
    Object? solutionFiles = null,
    Object? grade = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            studentId: null == studentId
                ? _value.studentId
                : studentId // ignore: cast_nullable_to_non_nullable
                      as String,
            studentName: null == studentName
                ? _value.studentName
                : studentName // ignore: cast_nullable_to_non_nullable
                      as String,
            studentUniversity: freezed == studentUniversity
                ? _value.studentUniversity
                : studentUniversity // ignore: cast_nullable_to_non_nullable
                      as String?,
            studentSpecialization: freezed == studentSpecialization
                ? _value.studentSpecialization
                : studentSpecialization // ignore: cast_nullable_to_non_nullable
                      as String?,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as TaskType,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            deadline: null == deadline
                ? _value.deadline
                : deadline // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            assignedTo: freezed == assignedTo
                ? _value.assignedTo
                : assignedTo // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as TaskStatus,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriority,
            submittedFiles: null == submittedFiles
                ? _value.submittedFiles
                : submittedFiles // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            solutionFiles: null == solutionFiles
                ? _value.solutionFiles
                : solutionFiles // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            grade: freezed == grade
                ? _value.grade
                : grade // ignore: cast_nullable_to_non_nullable
                      as double?,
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
abstract class _$$TaskModelImplCopyWith<$Res>
    implements $TaskModelCopyWith<$Res> {
  factory _$$TaskModelImplCopyWith(
    _$TaskModelImpl value,
    $Res Function(_$TaskModelImpl) then,
  ) = __$$TaskModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String studentId,
    String studentName,
    String? studentUniversity,
    String? studentSpecialization,
    TaskType type,
    String title,
    String? description,
    DateTime deadline,
    String? assignedTo,
    TaskStatus status,
    TaskPriority priority,
    List<String> submittedFiles,
    List<String> solutionFiles,
    double? grade,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$TaskModelImplCopyWithImpl<$Res>
    extends _$TaskModelCopyWithImpl<$Res, _$TaskModelImpl>
    implements _$$TaskModelImplCopyWith<$Res> {
  __$$TaskModelImplCopyWithImpl(
    _$TaskModelImpl _value,
    $Res Function(_$TaskModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? studentId = null,
    Object? studentName = null,
    Object? studentUniversity = freezed,
    Object? studentSpecialization = freezed,
    Object? type = null,
    Object? title = null,
    Object? description = freezed,
    Object? deadline = null,
    Object? assignedTo = freezed,
    Object? status = null,
    Object? priority = null,
    Object? submittedFiles = null,
    Object? solutionFiles = null,
    Object? grade = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$TaskModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        studentId: null == studentId
            ? _value.studentId
            : studentId // ignore: cast_nullable_to_non_nullable
                  as String,
        studentName: null == studentName
            ? _value.studentName
            : studentName // ignore: cast_nullable_to_non_nullable
                  as String,
        studentUniversity: freezed == studentUniversity
            ? _value.studentUniversity
            : studentUniversity // ignore: cast_nullable_to_non_nullable
                  as String?,
        studentSpecialization: freezed == studentSpecialization
            ? _value.studentSpecialization
            : studentSpecialization // ignore: cast_nullable_to_non_nullable
                  as String?,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as TaskType,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        deadline: null == deadline
            ? _value.deadline
            : deadline // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        assignedTo: freezed == assignedTo
            ? _value.assignedTo
            : assignedTo // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as TaskStatus,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriority,
        submittedFiles: null == submittedFiles
            ? _value._submittedFiles
            : submittedFiles // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        solutionFiles: null == solutionFiles
            ? _value._solutionFiles
            : solutionFiles // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        grade: freezed == grade
            ? _value.grade
            : grade // ignore: cast_nullable_to_non_nullable
                  as double?,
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
class _$TaskModelImpl implements _TaskModel {
  const _$TaskModelImpl({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.studentUniversity,
    this.studentSpecialization,
    required this.type,
    required this.title,
    this.description,
    required this.deadline,
    this.assignedTo,
    required this.status,
    required this.priority,
    final List<String> submittedFiles = const [],
    final List<String> solutionFiles = const [],
    this.grade,
    required this.createdAt,
    required this.updatedAt,
  }) : _submittedFiles = submittedFiles,
       _solutionFiles = solutionFiles;

  factory _$TaskModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskModelImplFromJson(json);

  @override
  final String id;
  @override
  final String studentId;
  @override
  final String studentName;
  // Denormalized for dashboard display
  @override
  final String? studentUniversity;
  // Denormalized for dashboard display
  @override
  final String? studentSpecialization;
  // Denormalized for dashboard display
  @override
  final TaskType type;
  @override
  final String title;
  @override
  final String? description;
  @override
  final DateTime deadline;
  @override
  final String? assignedTo;
  @override
  final TaskStatus status;
  @override
  final TaskPriority priority;
  final List<String> _submittedFiles;
  @override
  @JsonKey()
  List<String> get submittedFiles {
    if (_submittedFiles is EqualUnmodifiableListView) return _submittedFiles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_submittedFiles);
  }

  final List<String> _solutionFiles;
  @override
  @JsonKey()
  List<String> get solutionFiles {
    if (_solutionFiles is EqualUnmodifiableListView) return _solutionFiles;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_solutionFiles);
  }

  @override
  final double? grade;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'TaskModel(id: $id, studentId: $studentId, studentName: $studentName, studentUniversity: $studentUniversity, studentSpecialization: $studentSpecialization, type: $type, title: $title, description: $description, deadline: $deadline, assignedTo: $assignedTo, status: $status, priority: $priority, submittedFiles: $submittedFiles, solutionFiles: $solutionFiles, grade: $grade, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.studentName, studentName) ||
                other.studentName == studentName) &&
            (identical(other.studentUniversity, studentUniversity) ||
                other.studentUniversity == studentUniversity) &&
            (identical(other.studentSpecialization, studentSpecialization) ||
                other.studentSpecialization == studentSpecialization) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.deadline, deadline) ||
                other.deadline == deadline) &&
            (identical(other.assignedTo, assignedTo) ||
                other.assignedTo == assignedTo) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            const DeepCollectionEquality().equals(
              other._submittedFiles,
              _submittedFiles,
            ) &&
            const DeepCollectionEquality().equals(
              other._solutionFiles,
              _solutionFiles,
            ) &&
            (identical(other.grade, grade) || other.grade == grade) &&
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
    studentName,
    studentUniversity,
    studentSpecialization,
    type,
    title,
    description,
    deadline,
    assignedTo,
    status,
    priority,
    const DeepCollectionEquality().hash(_submittedFiles),
    const DeepCollectionEquality().hash(_solutionFiles),
    grade,
    createdAt,
    updatedAt,
  );

  /// Create a copy of TaskModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskModelImplCopyWith<_$TaskModelImpl> get copyWith =>
      __$$TaskModelImplCopyWithImpl<_$TaskModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskModelImplToJson(this);
  }
}

abstract class _TaskModel implements TaskModel {
  const factory _TaskModel({
    required final String id,
    required final String studentId,
    required final String studentName,
    final String? studentUniversity,
    final String? studentSpecialization,
    required final TaskType type,
    required final String title,
    final String? description,
    required final DateTime deadline,
    final String? assignedTo,
    required final TaskStatus status,
    required final TaskPriority priority,
    final List<String> submittedFiles,
    final List<String> solutionFiles,
    final double? grade,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$TaskModelImpl;

  factory _TaskModel.fromJson(Map<String, dynamic> json) =
      _$TaskModelImpl.fromJson;

  @override
  String get id;
  @override
  String get studentId;
  @override
  String get studentName; // Denormalized for dashboard display
  @override
  String? get studentUniversity; // Denormalized for dashboard display
  @override
  String? get studentSpecialization; // Denormalized for dashboard display
  @override
  TaskType get type;
  @override
  String get title;
  @override
  String? get description;
  @override
  DateTime get deadline;
  @override
  String? get assignedTo;
  @override
  TaskStatus get status;
  @override
  TaskPriority get priority;
  @override
  List<String> get submittedFiles;
  @override
  List<String> get solutionFiles;
  @override
  double? get grade;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of TaskModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskModelImplCopyWith<_$TaskModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
