import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'log_model.freezed.dart';
part 'log_model.g.dart';

@freezed
class LogModel with _$LogModel {
  const factory LogModel({
    required String id,
    required String actorId,
    required String actorName,
    required String action,
    required String details,
    required DateTime timestamp,
  }) = _LogModel;

  factory LogModel.fromJson(Map<String, dynamic> json) =>
      _$LogModelFromJson(json);

  factory LogModel.fromFirestore(DocumentSnapshot doc) {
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

    return LogModel.fromJson({
      ...data,
      'id': doc.id,
      'timestamp': timestamp.toIso8601String(),
    });
  }
}
