import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/student_model.dart';
import '../../core/constants/enums.dart';

class StudentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'students';

  Future<void> addStudent(StudentModel student) async {
    await _firestore
        .collection(_collection)
        .doc(student.id)
        .set(student.toJson());
  }

  Future<void> bulkAddStudents(List<StudentModel> students) async {
    for (var i = 0; i < students.length; i += 500) {
      final batch = _firestore.batch();
      final end = (i + 500 > students.length) ? students.length : i + 500;
      final chunk = students.sublist(i, end);

      for (var student in chunk) {
        final docRef = _firestore.collection(_collection).doc(student.id);
        batch.set(docRef, student.toJson());
      }
      await batch.commit();
    }
  }

  Future<void> updateStudent(StudentModel student) async {
    await _firestore
        .collection(_collection)
        .doc(student.id)
        .update(student.toJson());
  }

  Future<void> updateStudentStatus(String studentId, dynamic status) async {
    // Dynamic to accept enum or string, handle internally
    String statusStr = status is StudentStatus
        ? status.name
        : status.toString();
    await _firestore.collection(_collection).doc(studentId).update({
      'status': statusStr,
    });
  }

  Future<void> deleteStudent(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }

  Future<StudentModel?> getStudent(String id) async {
    if (id.isEmpty) return null;
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return StudentModel.fromFirestore(doc);
    }
    return null;
  }

  Stream<List<StudentModel>> searchStudents(String query) {
    final stream = _firestore.collection(_collection).snapshots();

    return stream.map((snapshot) {
      final students = snapshot.docs
          .map((doc) => StudentModel.fromFirestore(doc))
          .toList();

      // Sort client-side to ensure all students are included even if createdAt is missing/null in Firestore index
      students.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      if (query.isEmpty) {
        return students;
      }

      final lowercaseQuery = query.toLowerCase();
      return students.where((student) {
        return student.name.toLowerCase().contains(lowercaseQuery) ||
            student.phone.contains(lowercaseQuery) ||
            student.id.toLowerCase().contains(lowercaseQuery) ||
            student.university.toLowerCase().contains(lowercaseQuery) ||
            student.specialization.toLowerCase().contains(lowercaseQuery);
      }).toList();
    });
  }

  Stream<List<StudentModel>> getStudentsByUniversity(String university) {
    return _firestore
        .collection(_collection)
        .where('university', isEqualTo: university)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => StudentModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> updateStudentBalance(String studentId, double amount) async {
    await _firestore.collection(_collection).doc(studentId).update({
      'balance': FieldValue.increment(amount),
    });
  }

  Stream<double> getTotalBalance() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs.fold(0.0, (sum, doc) {
        final data = doc.data();
        return sum + (data['balance'] ?? 0.0).toDouble();
      });
    });
  }

  Stream<Map<String, double>> getRevenueByUniversity() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      final breakdown = <String, double>{};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final university = data['university'] ?? 'غير معروف';
        final balance = (data['balance'] ?? 0.0).toDouble();
        breakdown[university] = (breakdown[university] ?? 0.0) + balance;
      }
      return breakdown;
    });
  }

  Stream<StudentModel?> getStudentById(String studentId) {
    if (studentId.isEmpty) return Stream.value(null);
    return _firestore.collection(_collection).doc(studentId).snapshots().map((
      doc,
    ) {
      if (doc.exists) {
        return StudentModel.fromFirestore(doc);
      }
      return null;
    });
  }

  Future<List<StudentModel>> getAllStudentsFuture() async {
    final snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
  }
}
