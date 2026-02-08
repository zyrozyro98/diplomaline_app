import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/message_model.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'staff_chat';

  Stream<List<MessageModel>> getMessages(String channelId) {
    return _firestore
        .collection(_collection)
        .where('channelId', isEqualTo: channelId)
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Helper for Admins to see all distinct channels
  // In a real app with many users, you might want a separate 'channels' collection
  // For simplicity here, we can fetch users and link them
  Stream<List<String>> getActiveChannels() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => doc.data()['channelId'] as String?)
          .whereType<String>()
          .toSet()
          .toList();
    });
  }

  Future<void> sendMessage(MessageModel message) async {
    await _firestore.collection(_collection).doc(message.id).set({
      ...message.toJson(),
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
