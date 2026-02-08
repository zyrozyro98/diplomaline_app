import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'message_model.freezed.dart';
part 'message_model.g.dart';

@freezed
class MessageModel with _$MessageModel {
  const factory MessageModel({
    required String id,
    required String senderId,
    required String senderName,
    required String text,
    required DateTime timestamp,
    String? imageUrl,
    String? channelId,
  }) = _MessageModel;

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final timestampRaw = data['timestamp'];

    DateTime timestamp;
    if (timestampRaw is Timestamp) {
      timestamp = timestampRaw.toDate();
    } else if (timestampRaw is String) {
      timestamp = DateTime.parse(timestampRaw);
    } else {
      timestamp = DateTime.now();
    }

    return MessageModel.fromJson({
      ...data,
      'id': doc.id,
      'timestamp': timestamp.toIso8601String(),
    });
  }
}
