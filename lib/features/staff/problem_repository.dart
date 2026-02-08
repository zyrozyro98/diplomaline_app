import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/problem_model.dart';
import '../../core/constants/enums.dart';

class ProblemRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'problems';

  Future<void> reportProblem(ProblemModel problem) async {
    await _firestore
        .collection(_collection)
        .doc(problem.id)
        .set(problem.toJson());
  }

  Stream<List<ProblemModel>> getRecentProblems() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProblemModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> updateProblemStatus(
    String problemId,
    ProblemStatus status, {
    String? solution,
    String? solutionBase64,
  }) async {
    final updates = {
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (solution != null) {
      updates['solution'] = solution;
    }
    if (solutionBase64 != null) {
      updates['solutionBase64'] = solutionBase64;
    }
    await _firestore.collection(_collection).doc(problemId).update(updates);
  }

  Future<void> assignProblem(String problemId, String staffId) async {
    await _firestore.collection(_collection).doc(problemId).update({
      'assignedTo': staffId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ProblemModel>> getProblemsByStudent(String studentId) {
    return _firestore
        .collection(_collection)
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProblemModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> saveReportData(String problemId, List<String> studentIds) async {
    await _firestore.collection('problem_metadata').doc(problemId).set({
      'studentIds': studentIds,
    });
  }

  Future<List<String>> getReportData(String problemId) async {
    final doc = await _firestore
        .collection('problem_metadata')
        .doc(problemId)
        .get();
    if (doc.exists && doc.data() != null) {
      return List<String>.from(doc.data()!['studentIds'] ?? []);
    }
    return [];
  }

  Future<void> markStudentAsSolved(String problemId, String studentId) async {
    await _firestore.collection('problem_metadata').doc(problemId).update({
      'solvedStudentIds': FieldValue.arrayUnion([studentId]),
    });
  }

  Future<List<String>> getSolvedStudentIds(String problemId) async {
    final doc = await _firestore
        .collection('problem_metadata')
        .doc(problemId)
        .get();
    if (doc.exists && doc.data() != null) {
      return List<String>.from(doc.data()!['solvedStudentIds'] ?? []);
    }
    return [];
  }
}
