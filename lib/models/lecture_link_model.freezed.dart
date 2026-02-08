// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lecture_link_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

LectureLinkModel _$LectureLinkModelFromJson(Map<String, dynamic> json) {
  return _LectureLinkModel.fromJson(json);
}

/// @nodoc
mixin _$LectureLinkModel {
  String get id => throw _privateConstructorUsedError;
  String get university => throw _privateConstructorUsedError;
  String get specialization => throw _privateConstructorUsedError;
  String get linkUrl => throw _privateConstructorUsedError;
  String get sentBy => throw _privateConstructorUsedError; // Staff ID
  String get sentByName => throw _privateConstructorUsedError; // Staff Name
  DateTime get createdAt => throw _privateConstructorUsedError;
  LectureLinkStatus get status => throw _privateConstructorUsedError;
  String? get validationNote => throw _privateConstructorUsedError;
  String? get validatedBy => throw _privateConstructorUsedError;

  /// Serializes this LectureLinkModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of LectureLinkModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $LectureLinkModelCopyWith<LectureLinkModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $LectureLinkModelCopyWith<$Res> {
  factory $LectureLinkModelCopyWith(
    LectureLinkModel value,
    $Res Function(LectureLinkModel) then,
  ) = _$LectureLinkModelCopyWithImpl<$Res, LectureLinkModel>;
  @useResult
  $Res call({
    String id,
    String university,
    String specialization,
    String linkUrl,
    String sentBy,
    String sentByName,
    DateTime createdAt,
    LectureLinkStatus status,
    String? validationNote,
    String? validatedBy,
  });
}

/// @nodoc
class _$LectureLinkModelCopyWithImpl<$Res, $Val extends LectureLinkModel>
    implements $LectureLinkModelCopyWith<$Res> {
  _$LectureLinkModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of LectureLinkModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? university = null,
    Object? specialization = null,
    Object? linkUrl = null,
    Object? sentBy = null,
    Object? sentByName = null,
    Object? createdAt = null,
    Object? status = null,
    Object? validationNote = freezed,
    Object? validatedBy = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            university: null == university
                ? _value.university
                : university // ignore: cast_nullable_to_non_nullable
                      as String,
            specialization: null == specialization
                ? _value.specialization
                : specialization // ignore: cast_nullable_to_non_nullable
                      as String,
            linkUrl: null == linkUrl
                ? _value.linkUrl
                : linkUrl // ignore: cast_nullable_to_non_nullable
                      as String,
            sentBy: null == sentBy
                ? _value.sentBy
                : sentBy // ignore: cast_nullable_to_non_nullable
                      as String,
            sentByName: null == sentByName
                ? _value.sentByName
                : sentByName // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as LectureLinkStatus,
            validationNote: freezed == validationNote
                ? _value.validationNote
                : validationNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            validatedBy: freezed == validatedBy
                ? _value.validatedBy
                : validatedBy // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$LectureLinkModelImplCopyWith<$Res>
    implements $LectureLinkModelCopyWith<$Res> {
  factory _$$LectureLinkModelImplCopyWith(
    _$LectureLinkModelImpl value,
    $Res Function(_$LectureLinkModelImpl) then,
  ) = __$$LectureLinkModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String university,
    String specialization,
    String linkUrl,
    String sentBy,
    String sentByName,
    DateTime createdAt,
    LectureLinkStatus status,
    String? validationNote,
    String? validatedBy,
  });
}

/// @nodoc
class __$$LectureLinkModelImplCopyWithImpl<$Res>
    extends _$LectureLinkModelCopyWithImpl<$Res, _$LectureLinkModelImpl>
    implements _$$LectureLinkModelImplCopyWith<$Res> {
  __$$LectureLinkModelImplCopyWithImpl(
    _$LectureLinkModelImpl _value,
    $Res Function(_$LectureLinkModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of LectureLinkModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? university = null,
    Object? specialization = null,
    Object? linkUrl = null,
    Object? sentBy = null,
    Object? sentByName = null,
    Object? createdAt = null,
    Object? status = null,
    Object? validationNote = freezed,
    Object? validatedBy = freezed,
  }) {
    return _then(
      _$LectureLinkModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        university: null == university
            ? _value.university
            : university // ignore: cast_nullable_to_non_nullable
                  as String,
        specialization: null == specialization
            ? _value.specialization
            : specialization // ignore: cast_nullable_to_non_nullable
                  as String,
        linkUrl: null == linkUrl
            ? _value.linkUrl
            : linkUrl // ignore: cast_nullable_to_non_nullable
                  as String,
        sentBy: null == sentBy
            ? _value.sentBy
            : sentBy // ignore: cast_nullable_to_non_nullable
                  as String,
        sentByName: null == sentByName
            ? _value.sentByName
            : sentByName // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as LectureLinkStatus,
        validationNote: freezed == validationNote
            ? _value.validationNote
            : validationNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        validatedBy: freezed == validatedBy
            ? _value.validatedBy
            : validatedBy // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$LectureLinkModelImpl implements _LectureLinkModel {
  const _$LectureLinkModelImpl({
    required this.id,
    required this.university,
    required this.specialization,
    required this.linkUrl,
    required this.sentBy,
    required this.sentByName,
    required this.createdAt,
    required this.status,
    this.validationNote,
    this.validatedBy,
  });

  factory _$LectureLinkModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$LectureLinkModelImplFromJson(json);

  @override
  final String id;
  @override
  final String university;
  @override
  final String specialization;
  @override
  final String linkUrl;
  @override
  final String sentBy;
  // Staff ID
  @override
  final String sentByName;
  // Staff Name
  @override
  final DateTime createdAt;
  @override
  final LectureLinkStatus status;
  @override
  final String? validationNote;
  @override
  final String? validatedBy;

  @override
  String toString() {
    return 'LectureLinkModel(id: $id, university: $university, specialization: $specialization, linkUrl: $linkUrl, sentBy: $sentBy, sentByName: $sentByName, createdAt: $createdAt, status: $status, validationNote: $validationNote, validatedBy: $validatedBy)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LectureLinkModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.university, university) ||
                other.university == university) &&
            (identical(other.specialization, specialization) ||
                other.specialization == specialization) &&
            (identical(other.linkUrl, linkUrl) || other.linkUrl == linkUrl) &&
            (identical(other.sentBy, sentBy) || other.sentBy == sentBy) &&
            (identical(other.sentByName, sentByName) ||
                other.sentByName == sentByName) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.validationNote, validationNote) ||
                other.validationNote == validationNote) &&
            (identical(other.validatedBy, validatedBy) ||
                other.validatedBy == validatedBy));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    university,
    specialization,
    linkUrl,
    sentBy,
    sentByName,
    createdAt,
    status,
    validationNote,
    validatedBy,
  );

  /// Create a copy of LectureLinkModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$LectureLinkModelImplCopyWith<_$LectureLinkModelImpl> get copyWith =>
      __$$LectureLinkModelImplCopyWithImpl<_$LectureLinkModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$LectureLinkModelImplToJson(this);
  }
}

abstract class _LectureLinkModel implements LectureLinkModel {
  const factory _LectureLinkModel({
    required final String id,
    required final String university,
    required final String specialization,
    required final String linkUrl,
    required final String sentBy,
    required final String sentByName,
    required final DateTime createdAt,
    required final LectureLinkStatus status,
    final String? validationNote,
    final String? validatedBy,
  }) = _$LectureLinkModelImpl;

  factory _LectureLinkModel.fromJson(Map<String, dynamic> json) =
      _$LectureLinkModelImpl.fromJson;

  @override
  String get id;
  @override
  String get university;
  @override
  String get specialization;
  @override
  String get linkUrl;
  @override
  String get sentBy; // Staff ID
  @override
  String get sentByName; // Staff Name
  @override
  DateTime get createdAt;
  @override
  LectureLinkStatus get status;
  @override
  String? get validationNote;
  @override
  String? get validatedBy;

  /// Create a copy of LectureLinkModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$LectureLinkModelImplCopyWith<_$LectureLinkModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
