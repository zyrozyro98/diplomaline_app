// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PaymentModelImpl _$$PaymentModelImplFromJson(Map<String, dynamic> json) =>
    _$PaymentModelImpl(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      studentName: json['studentName'] as String,
      amount: (json['amount'] as num).toDouble(),
      receiptUrl: json['receiptUrl'] as String?,
      paymentDate: DateTime.parse(json['paymentDate'] as String),
      verifiedBy: json['verifiedBy'] as String?,
      paymentMethod: $enumDecode(_$PaymentMethodEnumMap, json['paymentMethod']),
      referenceNumber: json['referenceNumber'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$PaymentModelImplToJson(_$PaymentModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'studentId': instance.studentId,
      'studentName': instance.studentName,
      'amount': instance.amount,
      'receiptUrl': instance.receiptUrl,
      'paymentDate': instance.paymentDate.toIso8601String(),
      'verifiedBy': instance.verifiedBy,
      'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod]!,
      'referenceNumber': instance.referenceNumber,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$PaymentMethodEnumMap = {
  PaymentMethod.alRajhi: 'alRajhi',
  PaymentMethod.alinma: 'alinma',
  PaymentMethod.alJazira: 'alJazira',
};
