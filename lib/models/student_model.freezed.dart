// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

StudentModel _$StudentModelFromJson(Map<String, dynamic> json) {
  return _StudentModel.fromJson(json);
}

/// @nodoc
mixin _$StudentModel {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get university => throw _privateConstructorUsedError;
  String get specialization => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get platformUsername => throw _privateConstructorUsedError;
  String get platformPassword => throw _privateConstructorUsedError;
  double get balance => throw _privateConstructorUsedError;
  String? get batch => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  StudentStatus get status => throw _privateConstructorUsedError;
  String? get assignedEmployeeId => throw _privateConstructorUsedError;
  String? get lectureLink => throw _privateConstructorUsedError;
  String? get platformUrl => throw _privateConstructorUsedError;

  /// Serializes this StudentModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StudentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StudentModelCopyWith<StudentModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StudentModelCopyWith<$Res> {
  factory $StudentModelCopyWith(
    StudentModel value,
    $Res Function(StudentModel) then,
  ) = _$StudentModelCopyWithImpl<$Res, StudentModel>;
  @useResult
  $Res call({
    String id,
    String name,
    String phone,
    String university,
    String specialization,
    String email,
    String platformUsername,
    String platformPassword,
    double balance,
    String? batch,
    DateTime createdAt,
    StudentStatus status,
    String? assignedEmployeeId,
    String? lectureLink,
    String? platformUrl,
  });
}

/// @nodoc
class _$StudentModelCopyWithImpl<$Res, $Val extends StudentModel>
    implements $StudentModelCopyWith<$Res> {
  _$StudentModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StudentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? phone = null,
    Object? university = null,
    Object? specialization = null,
    Object? email = null,
    Object? platformUsername = null,
    Object? platformPassword = null,
    Object? balance = null,
    Object? batch = freezed,
    Object? createdAt = null,
    Object? status = null,
    Object? assignedEmployeeId = freezed,
    Object? lectureLink = freezed,
    Object? platformUrl = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            phone: null == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                      as String,
            university: null == university
                ? _value.university
                : university // ignore: cast_nullable_to_non_nullable
                      as String,
            specialization: null == specialization
                ? _value.specialization
                : specialization // ignore: cast_nullable_to_non_nullable
                      as String,
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            platformUsername: null == platformUsername
                ? _value.platformUsername
                : platformUsername // ignore: cast_nullable_to_non_nullable
                      as String,
            platformPassword: null == platformPassword
                ? _value.platformPassword
                : platformPassword // ignore: cast_nullable_to_non_nullable
                      as String,
            balance: null == balance
                ? _value.balance
                : balance // ignore: cast_nullable_to_non_nullable
                      as double,
            batch: freezed == batch
                ? _value.batch
                : batch // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as StudentStatus,
            assignedEmployeeId: freezed == assignedEmployeeId
                ? _value.assignedEmployeeId
                : assignedEmployeeId // ignore: cast_nullable_to_non_nullable
                      as String?,
            lectureLink: freezed == lectureLink
                ? _value.lectureLink
                : lectureLink // ignore: cast_nullable_to_non_nullable
                      as String?,
            platformUrl: freezed == platformUrl
                ? _value.platformUrl
                : platformUrl // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$StudentModelImplCopyWith<$Res>
    implements $StudentModelCopyWith<$Res> {
  factory _$$StudentModelImplCopyWith(
    _$StudentModelImpl value,
    $Res Function(_$StudentModelImpl) then,
  ) = __$$StudentModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String phone,
    String university,
    String specialization,
    String email,
    String platformUsername,
    String platformPassword,
    double balance,
    String? batch,
    DateTime createdAt,
    StudentStatus status,
    String? assignedEmployeeId,
    String? lectureLink,
    String? platformUrl,
  });
}

/// @nodoc
class __$$StudentModelImplCopyWithImpl<$Res>
    extends _$StudentModelCopyWithImpl<$Res, _$StudentModelImpl>
    implements _$$StudentModelImplCopyWith<$Res> {
  __$$StudentModelImplCopyWithImpl(
    _$StudentModelImpl _value,
    $Res Function(_$StudentModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of StudentModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? phone = null,
    Object? university = null,
    Object? specialization = null,
    Object? email = null,
    Object? platformUsername = null,
    Object? platformPassword = null,
    Object? balance = null,
    Object? batch = freezed,
    Object? createdAt = null,
    Object? status = null,
    Object? assignedEmployeeId = freezed,
    Object? lectureLink = freezed,
    Object? platformUrl = freezed,
  }) {
    return _then(
      _$StudentModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        phone: null == phone
            ? _value.phone
            : phone // ignore: cast_nullable_to_non_nullable
                  as String,
        university: null == university
            ? _value.university
            : university // ignore: cast_nullable_to_non_nullable
                  as String,
        specialization: null == specialization
            ? _value.specialization
            : specialization // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        platformUsername: null == platformUsername
            ? _value.platformUsername
            : platformUsername // ignore: cast_nullable_to_non_nullable
                  as String,
        platformPassword: null == platformPassword
            ? _value.platformPassword
            : platformPassword // ignore: cast_nullable_to_non_nullable
                  as String,
        balance: null == balance
            ? _value.balance
            : balance // ignore: cast_nullable_to_non_nullable
                  as double,
        batch: freezed == batch
            ? _value.batch
            : batch // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as StudentStatus,
        assignedEmployeeId: freezed == assignedEmployeeId
            ? _value.assignedEmployeeId
            : assignedEmployeeId // ignore: cast_nullable_to_non_nullable
                  as String?,
        lectureLink: freezed == lectureLink
            ? _value.lectureLink
            : lectureLink // ignore: cast_nullable_to_non_nullable
                  as String?,
        platformUrl: freezed == platformUrl
            ? _value.platformUrl
            : platformUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$StudentModelImpl implements _StudentModel {
  const _$StudentModelImpl({
    required this.id,
    required this.name,
    required this.phone,
    required this.university,
    required this.specialization,
    required this.email,
    required this.platformUsername,
    required this.platformPassword,
    this.balance = 0.0,
    this.batch,
    required this.createdAt,
    required this.status,
    this.assignedEmployeeId,
    this.lectureLink,
    this.platformUrl,
  });

  factory _$StudentModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$StudentModelImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String phone;
  @override
  final String university;
  @override
  final String specialization;
  @override
  final String email;
  @override
  final String platformUsername;
  @override
  final String platformPassword;
  @override
  @JsonKey()
  final double balance;
  @override
  final String? batch;
  @override
  final DateTime createdAt;
  @override
  final StudentStatus status;
  @override
  final String? assignedEmployeeId;
  @override
  final String? lectureLink;
  @override
  final String? platformUrl;

  @override
  String toString() {
    return 'StudentModel(id: $id, name: $name, phone: $phone, university: $university, specialization: $specialization, email: $email, platformUsername: $platformUsername, platformPassword: $platformPassword, balance: $balance, batch: $batch, createdAt: $createdAt, status: $status, assignedEmployeeId: $assignedEmployeeId, lectureLink: $lectureLink, platformUrl: $platformUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StudentModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.university, university) ||
                other.university == university) &&
            (identical(other.specialization, specialization) ||
                other.specialization == specialization) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.platformUsername, platformUsername) ||
                other.platformUsername == platformUsername) &&
            (identical(other.platformPassword, platformPassword) ||
                other.platformPassword == platformPassword) &&
            (identical(other.balance, balance) || other.balance == balance) &&
            (identical(other.batch, batch) || other.batch == batch) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.assignedEmployeeId, assignedEmployeeId) ||
                other.assignedEmployeeId == assignedEmployeeId) &&
            (identical(other.lectureLink, lectureLink) ||
                other.lectureLink == lectureLink) &&
            (identical(other.platformUrl, platformUrl) ||
                other.platformUrl == platformUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    phone,
    university,
    specialization,
    email,
    platformUsername,
    platformPassword,
    balance,
    batch,
    createdAt,
    status,
    assignedEmployeeId,
    lectureLink,
    platformUrl,
  );

  /// Create a copy of StudentModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StudentModelImplCopyWith<_$StudentModelImpl> get copyWith =>
      __$$StudentModelImplCopyWithImpl<_$StudentModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StudentModelImplToJson(this);
  }
}

abstract class _StudentModel implements StudentModel {
  const factory _StudentModel({
    required final String id,
    required final String name,
    required final String phone,
    required final String university,
    required final String specialization,
    required final String email,
    required final String platformUsername,
    required final String platformPassword,
    final double balance,
    final String? batch,
    required final DateTime createdAt,
    required final StudentStatus status,
    final String? assignedEmployeeId,
    final String? lectureLink,
    final String? platformUrl,
  }) = _$StudentModelImpl;

  factory _StudentModel.fromJson(Map<String, dynamic> json) =
      _$StudentModelImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get phone;
  @override
  String get university;
  @override
  String get specialization;
  @override
  String get email;
  @override
  String get platformUsername;
  @override
  String get platformPassword;
  @override
  double get balance;
  @override
  String? get batch;
  @override
  DateTime get createdAt;
  @override
  StudentStatus get status;
  @override
  String? get assignedEmployeeId;
  @override
  String? get lectureLink;
  @override
  String? get platformUrl;

  /// Create a copy of StudentModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StudentModelImplCopyWith<_$StudentModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
