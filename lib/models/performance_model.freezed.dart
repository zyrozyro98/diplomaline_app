// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'performance_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

PerformanceModel _$PerformanceModelFromJson(Map<String, dynamic> json) {
  return _PerformanceModel.fromJson(json);
}

/// @nodoc
mixin _$PerformanceModel {
  String get id => throw _privateConstructorUsedError;
  String get employeeId => throw _privateConstructorUsedError;
  int get month => throw _privateConstructorUsedError;
  int get year => throw _privateConstructorUsedError;
  int get totalTasks => throw _privateConstructorUsedError;
  int get completedTasks => throw _privateConstructorUsedError;
  double get attendanceRate => throw _privateConstructorUsedError;
  double get problemResolutionRate => throw _privateConstructorUsedError;
  double get averageCompletionTime => throw _privateConstructorUsedError;
  double get rating => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this PerformanceModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PerformanceModelCopyWith<PerformanceModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PerformanceModelCopyWith<$Res> {
  factory $PerformanceModelCopyWith(
    PerformanceModel value,
    $Res Function(PerformanceModel) then,
  ) = _$PerformanceModelCopyWithImpl<$Res, PerformanceModel>;
  @useResult
  $Res call({
    String id,
    String employeeId,
    int month,
    int year,
    int totalTasks,
    int completedTasks,
    double attendanceRate,
    double problemResolutionRate,
    double averageCompletionTime,
    double rating,
    String? notes,
    DateTime createdAt,
  });
}

/// @nodoc
class _$PerformanceModelCopyWithImpl<$Res, $Val extends PerformanceModel>
    implements $PerformanceModelCopyWith<$Res> {
  _$PerformanceModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? employeeId = null,
    Object? month = null,
    Object? year = null,
    Object? totalTasks = null,
    Object? completedTasks = null,
    Object? attendanceRate = null,
    Object? problemResolutionRate = null,
    Object? averageCompletionTime = null,
    Object? rating = null,
    Object? notes = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            employeeId: null == employeeId
                ? _value.employeeId
                : employeeId // ignore: cast_nullable_to_non_nullable
                      as String,
            month: null == month
                ? _value.month
                : month // ignore: cast_nullable_to_non_nullable
                      as int,
            year: null == year
                ? _value.year
                : year // ignore: cast_nullable_to_non_nullable
                      as int,
            totalTasks: null == totalTasks
                ? _value.totalTasks
                : totalTasks // ignore: cast_nullable_to_non_nullable
                      as int,
            completedTasks: null == completedTasks
                ? _value.completedTasks
                : completedTasks // ignore: cast_nullable_to_non_nullable
                      as int,
            attendanceRate: null == attendanceRate
                ? _value.attendanceRate
                : attendanceRate // ignore: cast_nullable_to_non_nullable
                      as double,
            problemResolutionRate: null == problemResolutionRate
                ? _value.problemResolutionRate
                : problemResolutionRate // ignore: cast_nullable_to_non_nullable
                      as double,
            averageCompletionTime: null == averageCompletionTime
                ? _value.averageCompletionTime
                : averageCompletionTime // ignore: cast_nullable_to_non_nullable
                      as double,
            rating: null == rating
                ? _value.rating
                : rating // ignore: cast_nullable_to_non_nullable
                      as double,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PerformanceModelImplCopyWith<$Res>
    implements $PerformanceModelCopyWith<$Res> {
  factory _$$PerformanceModelImplCopyWith(
    _$PerformanceModelImpl value,
    $Res Function(_$PerformanceModelImpl) then,
  ) = __$$PerformanceModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String employeeId,
    int month,
    int year,
    int totalTasks,
    int completedTasks,
    double attendanceRate,
    double problemResolutionRate,
    double averageCompletionTime,
    double rating,
    String? notes,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$PerformanceModelImplCopyWithImpl<$Res>
    extends _$PerformanceModelCopyWithImpl<$Res, _$PerformanceModelImpl>
    implements _$$PerformanceModelImplCopyWith<$Res> {
  __$$PerformanceModelImplCopyWithImpl(
    _$PerformanceModelImpl _value,
    $Res Function(_$PerformanceModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? employeeId = null,
    Object? month = null,
    Object? year = null,
    Object? totalTasks = null,
    Object? completedTasks = null,
    Object? attendanceRate = null,
    Object? problemResolutionRate = null,
    Object? averageCompletionTime = null,
    Object? rating = null,
    Object? notes = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$PerformanceModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        employeeId: null == employeeId
            ? _value.employeeId
            : employeeId // ignore: cast_nullable_to_non_nullable
                  as String,
        month: null == month
            ? _value.month
            : month // ignore: cast_nullable_to_non_nullable
                  as int,
        year: null == year
            ? _value.year
            : year // ignore: cast_nullable_to_non_nullable
                  as int,
        totalTasks: null == totalTasks
            ? _value.totalTasks
            : totalTasks // ignore: cast_nullable_to_non_nullable
                  as int,
        completedTasks: null == completedTasks
            ? _value.completedTasks
            : completedTasks // ignore: cast_nullable_to_non_nullable
                  as int,
        attendanceRate: null == attendanceRate
            ? _value.attendanceRate
            : attendanceRate // ignore: cast_nullable_to_non_nullable
                  as double,
        problemResolutionRate: null == problemResolutionRate
            ? _value.problemResolutionRate
            : problemResolutionRate // ignore: cast_nullable_to_non_nullable
                  as double,
        averageCompletionTime: null == averageCompletionTime
            ? _value.averageCompletionTime
            : averageCompletionTime // ignore: cast_nullable_to_non_nullable
                  as double,
        rating: null == rating
            ? _value.rating
            : rating // ignore: cast_nullable_to_non_nullable
                  as double,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PerformanceModelImpl implements _PerformanceModel {
  const _$PerformanceModelImpl({
    required this.id,
    required this.employeeId,
    required this.month,
    required this.year,
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.attendanceRate = 0.0,
    this.problemResolutionRate = 0.0,
    this.averageCompletionTime = 0.0,
    this.rating = 0.0,
    this.notes,
    required this.createdAt,
  });

  factory _$PerformanceModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$PerformanceModelImplFromJson(json);

  @override
  final String id;
  @override
  final String employeeId;
  @override
  final int month;
  @override
  final int year;
  @override
  @JsonKey()
  final int totalTasks;
  @override
  @JsonKey()
  final int completedTasks;
  @override
  @JsonKey()
  final double attendanceRate;
  @override
  @JsonKey()
  final double problemResolutionRate;
  @override
  @JsonKey()
  final double averageCompletionTime;
  @override
  @JsonKey()
  final double rating;
  @override
  final String? notes;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'PerformanceModel(id: $id, employeeId: $employeeId, month: $month, year: $year, totalTasks: $totalTasks, completedTasks: $completedTasks, attendanceRate: $attendanceRate, problemResolutionRate: $problemResolutionRate, averageCompletionTime: $averageCompletionTime, rating: $rating, notes: $notes, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PerformanceModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.employeeId, employeeId) ||
                other.employeeId == employeeId) &&
            (identical(other.month, month) || other.month == month) &&
            (identical(other.year, year) || other.year == year) &&
            (identical(other.totalTasks, totalTasks) ||
                other.totalTasks == totalTasks) &&
            (identical(other.completedTasks, completedTasks) ||
                other.completedTasks == completedTasks) &&
            (identical(other.attendanceRate, attendanceRate) ||
                other.attendanceRate == attendanceRate) &&
            (identical(other.problemResolutionRate, problemResolutionRate) ||
                other.problemResolutionRate == problemResolutionRate) &&
            (identical(other.averageCompletionTime, averageCompletionTime) ||
                other.averageCompletionTime == averageCompletionTime) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    employeeId,
    month,
    year,
    totalTasks,
    completedTasks,
    attendanceRate,
    problemResolutionRate,
    averageCompletionTime,
    rating,
    notes,
    createdAt,
  );

  /// Create a copy of PerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PerformanceModelImplCopyWith<_$PerformanceModelImpl> get copyWith =>
      __$$PerformanceModelImplCopyWithImpl<_$PerformanceModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PerformanceModelImplToJson(this);
  }
}

abstract class _PerformanceModel implements PerformanceModel {
  const factory _PerformanceModel({
    required final String id,
    required final String employeeId,
    required final int month,
    required final int year,
    final int totalTasks,
    final int completedTasks,
    final double attendanceRate,
    final double problemResolutionRate,
    final double averageCompletionTime,
    final double rating,
    final String? notes,
    required final DateTime createdAt,
  }) = _$PerformanceModelImpl;

  factory _PerformanceModel.fromJson(Map<String, dynamic> json) =
      _$PerformanceModelImpl.fromJson;

  @override
  String get id;
  @override
  String get employeeId;
  @override
  int get month;
  @override
  int get year;
  @override
  int get totalTasks;
  @override
  int get completedTasks;
  @override
  double get attendanceRate;
  @override
  double get problemResolutionRate;
  @override
  double get averageCompletionTime;
  @override
  double get rating;
  @override
  String? get notes;
  @override
  DateTime get createdAt;

  /// Create a copy of PerformanceModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PerformanceModelImplCopyWith<_$PerformanceModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
