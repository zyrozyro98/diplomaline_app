import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/task_model.dart';
import '../../core/constants/enums.dart';
import '../../core/utils/app_utils.dart';

class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'tasks';

  Future<String> uploadTaskFile(File file, String taskId) async {
    // Smart Way: Convert image/file to Base64 to store in Firestore
    return await AppUtils.fileToBase64(file);
  }

  Future<void> createTask(TaskModel task) async {
    await _firestore.collection(_collection).doc(task.id).set(task.toJson());
  }

  Future<void> updateTaskStatus(
    String taskId,
    TaskStatus status, {
    List<String>? solutionFiles,
    String? assignedTo,
  }) async {
    final updates = {
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (solutionFiles != null) {
      updates['solutionFiles'] = solutionFiles;
    }
    if (assignedTo != null) {
      updates['assignedTo'] = assignedTo;
    }
    await _firestore.collection(_collection).doc(taskId).update(updates);
  }

  Future<void> completeTask(
    String taskId, {
    String? solutionNote,
    String? solutionImage,
  }) async {
    final updates = {
      'status': TaskStatus.completed.name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (solutionNote != null) updates['solutionNote'] = solutionNote;
    if (solutionImage != null) updates['solutionImage'] = solutionImage;

    await _firestore.collection(_collection).doc(taskId).update(updates);
  }

  Stream<List<TaskModel>> getTasksByType(TaskType type, {TaskStatus? status}) {
    var query = _firestore
        .collection(_collection)
        .where('type', isEqualTo: type.name);
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
    );
  }

  Stream<List<TaskModel>> getAssignedTasks(String employeeId) {
    return _firestore
        .collection(_collection)
        .where('assignedTo', isEqualTo: employeeId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }

  Stream<int> getActiveTasksCount() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: TaskStatus.pending.name)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Future<List<TaskModel>> getDailyCompletedTasks(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final snapshot = await _firestore
        .collection(_collection)
        .where('status', isEqualTo: TaskStatus.completed.name)
        .where('updatedAt', isGreaterThanOrEqualTo: startOfDay)
        .where('updatedAt', isLessThan: endOfDay)
        .get();

    return snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();
  }

  Stream<List<TaskModel>> getTasksByStudent(String studentId) {
    return _firestore
        .collection(_collection)
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }

  Stream<List<TaskModel>> getAllTasks() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }
}
