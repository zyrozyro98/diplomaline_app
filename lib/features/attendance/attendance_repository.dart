import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/attendance_model.dart';
import '../../core/utils/app_utils.dart';

class AttendanceRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'attendance';

  Future<String> uploadAttendanceImage(File image, String studentId) async {
    // Smart Way: Convert image to Base64 to store directly in Firestore
    // This avoids using any external storage service (Supabase/Firebase Storage)
    return await AppUtils.fileToBase64(image);
  }

  Future<void> recordAttendance(AttendanceModel attendance) async {
    await _firestore
        .collection(_collection)
        .doc(attendance.id)
        .set(attendance.toJson());
  }

  Stream<List<AttendanceModel>> getDailyAttendance(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    return _firestore
        .collection(_collection)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AttendanceModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<AttendanceModel>> getStudentAttendance(String studentId) {
    return _firestore
        .collection(_collection)
        .where('studentId', isEqualTo: studentId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AttendanceModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> markAsViewed(String attendanceId) async {
    await _firestore.collection(_collection).doc(attendanceId).update({
      'isViewed': true,
    });
  }

  Future<void> markAsCommunicated(String attendanceId) async {
    await _firestore.collection(_collection).doc(attendanceId).update({
      'isCommunicated': true,
    });
  }
}
