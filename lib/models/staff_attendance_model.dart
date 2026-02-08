import 'package:cloud_firestore/cloud_firestore.dart';

class StaffAttendanceModel {
  final String id;
  final String staffId;
  final String staffName;
  final DateTime date; // Normalized to yyyy-MM-dd
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String status; // 'present', 'absent', 'late', 'onLeave'
  final DateTime? lastActive;
  final String? notes;

  StaffAttendanceModel({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.lastActive,
    required this.status,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'staffId': staffId,
      'staffName': staffName,
      'date': Timestamp.fromDate(date),
      'checkIn': checkIn != null ? Timestamp.fromDate(checkIn!) : null,
      'checkOut': checkOut != null ? Timestamp.fromDate(checkOut!) : null,
      'lastActive': lastActive != null ? Timestamp.fromDate(lastActive!) : null,
      'status': status,
      'notes': notes,
    };
  }

  factory StaffAttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is String) return DateTime.parse(raw);
      return DateTime.now();
    }

    return StaffAttendanceModel(
      id: doc.id,
      staffId: data['staffId'] ?? '',
      staffName: data['staffName'] ?? '',
      date: parseDate(data['date']),
      checkIn: data['checkIn'] != null ? parseDate(data['checkIn']) : null,
      checkOut: data['checkOut'] != null ? parseDate(data['checkOut']) : null,
      lastActive: data['lastActive'] != null
          ? parseDate(data['lastActive'])
          : null,
      status: data['status'] ?? 'absent',
      notes: data['notes'],
    );
  }
}
