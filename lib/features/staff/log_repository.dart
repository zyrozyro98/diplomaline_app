import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/log_model.dart';
import 'package:uuid/uuid.dart';

class LogRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection =
      'logs'; // Changed from 'system_logs' to match firestore.rules

  Future<void> recordLog({
    required String actorId,
    required String actorName,
    required String action,
    required String details,
  }) async {
    final log = LogModel(
      id: const Uuid().v4(),
      actorId: actorId,
      actorName: actorName,
      action: action,
      details: details,
      timestamp: DateTime.now(),
    );
    await _firestore.collection(_collection).doc(log.id).set({
      ...log.toJson(),
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<LogModel>> getRecentLogs() {
    return _firestore
        .collection(_collection)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => LogModel.fromFirestore(doc)).toList(),
        );
  }

  Stream<List<LogModel>> getLogsByDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    return _firestore
        .collection(_collection)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('timestamp', isLessThan: Timestamp.fromDate(end))
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => LogModel.fromFirestore(doc)).toList(),
        );
  }
}
