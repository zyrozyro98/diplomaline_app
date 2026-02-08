import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/payment_model.dart';
import '../../core/utils/app_utils.dart';

class PaymentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'payments';

  Future<String> uploadReceipt(File image) async {
    return await AppUtils.fileToBase64(image);
  }

  Future<void> recordPayment(PaymentModel payment) async {
    await _firestore.runTransaction((transaction) async {
      // 1. Record the payment
      final paymentRef = _firestore.collection(_collection).doc(payment.id);
      transaction.set(paymentRef, payment.toJson());

      // 2. Update student balance
      final studentRef = _firestore
          .collection('students')
          .doc(payment.studentId);
      transaction.update(studentRef, {
        'balance': FieldValue.increment(payment.amount),
      });
    });
  }

  Stream<List<PaymentModel>> getStudentPayments(String studentId) {
    return _firestore
        .collection(_collection)
        .where('studentId', isEqualTo: studentId)
        .orderBy('paymentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<PaymentModel>> getDailyPayments(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    return _firestore
        .collection(_collection)
        .where('paymentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('paymentDate', isLessThan: Timestamp.fromDate(end))
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<PaymentModel>> watchPaymentsRange(DateTime start, DateTime end) {
    return _firestore
        .collection(_collection)
        .where('paymentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('paymentDate', isLessThan: Timestamp.fromDate(end))
        .orderBy('paymentDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PaymentModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<List<PaymentModel>> getPaymentsRangeFuture(
    DateTime start,
    DateTime end,
  ) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('paymentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('paymentDate', isLessThan: Timestamp.fromDate(end))
        .get();

    return snapshot.docs.map((doc) => PaymentModel.fromFirestore(doc)).toList();
  }

  Future<void> verifyPayment(String paymentId, String userId) async {
    await _firestore.collection(_collection).doc(paymentId).update({
      'verifiedBy': userId,
    });
  }
}
