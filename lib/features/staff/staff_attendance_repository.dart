import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/staff_attendance_model.dart';
import '../../core/utils/app_utils.dart';

class StaffAttendanceRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'staff_attendance';

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<StaffAttendanceModel?> getTodayAttendance(String staffId) async {
    final today = _normalizeDate(AppUtils.saudiNow);
    final snapshot = await _firestore
        .collection(_collection)
        .where('staffId', isEqualTo: staffId)
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .get();

    if (snapshot.docs.isNotEmpty) {
      return StaffAttendanceModel.fromFirestore(snapshot.docs.first);
    }
    return null;
  }

  Future<void> checkIn(String staffId, String staffName) async {
    final today = _normalizeDate(AppUtils.saudiNow);
    final now = AppUtils.saudiNow;

    // Check if already checked in
    final existing = await getTodayAttendance(staffId);
    if (existing != null) {
      throw 'لقد قمت بتسجيل الدخول بالفعل لهذا اليوم';
    }

    // Get working hours setting for late calculation
    final settingsDoc = await _firestore
        .collection('settings')
        .doc('working_hours')
        .get();
    final startTimeStr = settingsDoc.data()?['start'] ?? '08:00';
    final parts = startTimeStr.split(':');
    final startHour = int.parse(parts[0]);
    final startMin = int.parse(parts[1]);

    final shiftStart = DateTime(
      now.year,
      now.month,
      now.day,
      startHour,
      startMin,
    );
    final status = now.isAfter(shiftStart.add(const Duration(minutes: 15)))
        ? 'late'
        : 'present';

    final attendance = StaffAttendanceModel(
      id: '',
      staffId: staffId,
      staffName: staffName,
      date: today,
      checkIn: now,
      status: status,
    );

    await _firestore.collection(_collection).add(attendance.toJson());
  }

  Future<void> checkOut(String staffId) async {
    final today = _normalizeDate(AppUtils.saudiNow);
    final now = AppUtils.saudiNow;

    final snapshot = await _firestore
        .collection(_collection)
        .where('staffId', isEqualTo: staffId)
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .get();

    if (snapshot.docs.isNotEmpty) {
      final docId = snapshot.docs.first.id;
      await _firestore.collection(_collection).doc(docId).update({
        'checkOut': Timestamp.fromDate(now),
        'lastActive': Timestamp.fromDate(now),
      });
    }
  }

  Future<void> heartbeat(String staffId) async {
    final today = _normalizeDate(AppUtils.saudiNow);
    final now = AppUtils.saudiNow;

    final snapshot = await _firestore
        .collection(_collection)
        .where('staffId', isEqualTo: staffId)
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .get();

    if (snapshot.docs.isNotEmpty) {
      final docId = snapshot.docs.first.id;
      await _firestore.collection(_collection).doc(docId).update({
        'lastActive': Timestamp.fromDate(now),
      });
    }
  }

  Stream<List<StaffAttendanceModel>> getDailyAttendance(DateTime date) {
    final normalized = _normalizeDate(date);
    return _firestore
        .collection(_collection)
        .where('date', isEqualTo: Timestamp.fromDate(normalized))
        .snapshots()
        .map(
          (s) =>
              s.docs.map((d) => StaffAttendanceModel.fromFirestore(d)).toList(),
        );
  }

  Stream<StaffAttendanceModel?> watchTodayAttendance(String staffId) {
    final today = _normalizeDate(AppUtils.saudiNow);
    return _firestore
        .collection(_collection)
        .where('staffId', isEqualTo: staffId)
        .where('date', isEqualTo: Timestamp.fromDate(today))
        .snapshots()
        .map(
          (s) => s.docs.isNotEmpty
              ? StaffAttendanceModel.fromFirestore(s.docs.first)
              : null,
        );
  }

  Future<void> reconcileAttendance(String staffId) async {
    // Look for ANY open attendance record for this staff
    final snapshot = await _firestore
        .collection(_collection)
        .where('staffId', isEqualTo: staffId)
        .get();

    final now = AppUtils.saudiNow;

    for (var doc in snapshot.docs) {
      final attendance = StaffAttendanceModel.fromFirestore(doc);
      if (attendance.checkIn != null && attendance.checkOut == null) {
        final lastActive = attendance.lastActive ?? attendance.checkIn!;
        final diff = now.difference(lastActive);

        // If inactive for more than 1 hour, or it's a previous day
        final isPreviousDay = !_normalizeDate(
          attendance.date,
        ).isAtSameMomentAs(_normalizeDate(now));

        if (diff.inHours >= 1 || isPreviousDay) {
          await _firestore.collection(_collection).doc(doc.id).update({
            'checkOut': Timestamp.fromDate(lastActive),
            'notes': attendance.notes != null
                ? '${attendance.notes}\n[نظام]: تسجيل خروج تلقائي بسبب انقطاع الاتصال'
                : '[نظام]: تسجيل خروج تلقائي بسبب انقطاع الاتصال',
          });
        }
      }
    }
  }

  Stream<List<Map<String, dynamic>>> getStaffLeaderboard() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      final stats = <String, Map<String, dynamic>>{};
      for (var doc in snapshot.docs) {
        final data = StaffAttendanceModel.fromFirestore(doc);
        final staffId = data.staffId;
        if (!stats.containsKey(staffId)) {
          stats[staffId] = {
            'id': staffId,
            'name': data.staffName,
            'points': 0,
            'days': 0,
            'late': 0,
          };
        }
        stats[staffId]!['days'] += 1;
        if (data.status == 'present') {
          stats[staffId]!['points'] += 10;
        } else if (data.status == 'late') {
          stats[staffId]!['late'] += 1;
        }
      }

      // Also fetch bonuses from a hypothetical 'staff_rewards' collection if we want to be fancy
      // For now, let's keep it based on attendance status.

      final sorted = stats.values.toList()
        ..sort((a, b) => (b['points'] as int).compareTo(a['points'] as int));
      return sorted;
    });
  }

  Future<void> updateWorkingHours(String start, String end) async {
    await _firestore.collection('settings').doc('working_hours').set({
      'start': start,
      'end': end,
    });
  }

  Stream<Map<String, String>> watchWorkingHours() {
    return _firestore
        .collection('settings')
        .doc('working_hours')
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            return {
              'start': doc.data()?['start'] ?? '08:00',
              'end': doc.data()?['end'] ?? '16:00',
            };
          }
          return {'start': '08:00', 'end': '16:00'};
        });
  }
}
