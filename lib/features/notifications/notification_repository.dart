import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/notification_model.dart';

import '../../core/constants/enums.dart';

class NotificationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'notifications';

  Future<void> sendNotification(NotificationModel notification) async {
    await _firestore
        .collection(_collection)
        .doc(notification.id)
        .set(
          notification.toJson()
            ..['createdAt'] = Timestamp.fromDate(notification.createdAt),
        );
  }

  Stream<List<NotificationModel>> getMyNotifications(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NotificationModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> markAsRead(String notificationId) async {
    await _firestore.collection(_collection).doc(notificationId).update({
      'read': true,
    });
  }

  Future<void> markAllAsRead(String userId) async {
    final batch = _firestore.batch();
    final snapshot = await _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'read': true});
    }

    await batch.commit();
  }

  Future<void> notifyStaffByRoles({
    required List<UserRole> roles,
    required String title,
    required String body,
    required NotificationType type,
    Map<String, dynamic>? data,
  }) async {
    // 1. Get all staff with the target roles
    final staffSnapshot = await _firestore
        .collection('users')
        .where('role', whereIn: roles.map((r) => r.name).toList())
        .get();

    final batch = _firestore.batch();
    final now = DateTime.now();

    for (var doc in staffSnapshot.docs) {
      final notificationId =
          '${doc.id}_${now.millisecondsSinceEpoch}_${title.hashCode}';
      final notificationRef = _firestore
          .collection(_collection)
          .doc(notificationId);

      batch.set(notificationRef, {
        'id': notificationId,
        'userId': doc.id,
        'title': title,
        'body': body,
        'type': type.name,
        'read': false,
        'createdAt': Timestamp.fromDate(now),
        if (data != null) 'data': data,
      });
    }

    await batch.commit();
  }
}
