import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/lecture_link_model.dart';
import '../../core/constants/enums.dart';

class LectureLinkRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'lecture_links';

  Future<void> sendLink(LectureLinkModel link) async {
    await _firestore.collection(_collection).doc(link.id).set({
      ...link.toJson(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<LectureLinkModel>> getPendingLinks() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: LectureLinkStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LectureLinkModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<LectureLinkModel>> getAllLinks() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LectureLinkModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> updateStatus(
    String id,
    LectureLinkStatus status, {
    String? note,
    String? validatorId,
  }) async {
    final updates = <String, dynamic>{'status': status.name};
    if (note != null) {
      updates['validationNote'] = note;
    }
    if (validatorId != null) {
      updates['validatedBy'] = validatorId;
    }

    await _firestore.collection(_collection).doc(id).update(updates);
  }
}
