import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/enums.dart';

part 'payment_model.freezed.dart';
part 'payment_model.g.dart';

@freezed
class PaymentModel with _$PaymentModel {
  const factory PaymentModel({
    required String id,
    required String studentId,
    required String studentName,
    required double amount,
    String? receiptUrl,
    required DateTime paymentDate,
    String? verifiedBy,
    required PaymentMethod paymentMethod,
    String? referenceNumber,
    String? notes,
    required DateTime createdAt,
  }) = _PaymentModel;

  factory PaymentModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentModelFromJson(json);

  factory PaymentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final paymentDateRaw = data['paymentDate'];
    final createdAtRaw = data['createdAt'];

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.parse(raw);
      return DateTime.now();
    }

    return PaymentModel.fromJson({
      ...data,
      'id': doc.id,
      'paymentDate': parseDate(paymentDateRaw).toIso8601String(),
      'createdAt': parseDate(createdAtRaw).toIso8601String(),
    });
  }
}
