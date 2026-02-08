import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/staff_request_model.dart';
import '../../core/constants/enums.dart';

class RequestRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'staff_requests';

  Future<void> createRequest(StaffRequestModel request) async {
    await _firestore.collection(_collection).doc(request.id).set({
      ...request.toJson(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<StaffRequestModel>> getMyRequests(String userId) {
    return _firestore
        .collection(_collection)
        .where('requesterId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StaffRequestModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<StaffRequestModel>> getRequestsByType(List<RequestType> types) {
    // Firestore "in" query limits to 10
    final typeStrings = types.map((e) => e.name).toList();
    if (typeStrings.isEmpty) return Stream.value([]);

    return _firestore
        .collection(_collection)
        .where('type', whereIn: typeStrings)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StaffRequestModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Simplified: get all active requests for admin overview
  Stream<List<StaffRequestModel>> getAllRequests() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StaffRequestModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> updateRequestStatus(
    String requestId,
    RequestStatus status, {
    String? response,
  }) async {
    final updates = {
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (response != null) {
      updates['adminResponse'] = response;
    }
    await _firestore.collection(_collection).doc(requestId).update(updates);
  }
}
