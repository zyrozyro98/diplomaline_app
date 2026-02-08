import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<String>> getUniversities() {
    return _firestore.collection('settings').doc('general').snapshots().map((
      doc,
    ) {
      if (doc.exists &&
          doc.data() != null &&
          doc.data()!.containsKey('universities')) {
        return List<String>.from(doc.data()!['universities']);
      }
      return [];
    });
  }

  Stream<List<String>> getSpecializations() {
    return _firestore.collection('settings').doc('general').snapshots().map((
      doc,
    ) {
      if (doc.exists &&
          doc.data() != null &&
          doc.data()!.containsKey('specializations')) {
        return List<String>.from(doc.data()!['specializations']);
      }
      return [];
    });
  }

  Stream<List<String>> getBatches() {
    return _firestore.collection('settings').doc('general').snapshots().map((
      doc,
    ) {
      if (doc.exists &&
          doc.data() != null &&
          doc.data()!.containsKey('batches')) {
        return List<String>.from(doc.data()!['batches']);
      }
      return [];
    });
  }

  Future<void> addBatch(String name) async {
    if (name.trim().isEmpty) return;
    await _firestore.collection('settings').doc('general').set({
      'batches': FieldValue.arrayUnion([name.trim()]),
    }, SetOptions(merge: true));
  }

  Future<void> removeBatch(String name) async {
    await _firestore.collection('settings').doc('general').update({
      'batches': FieldValue.arrayRemove([name]),
    });
  }

  Future<void> addUniversity(String name, {String? url}) async {
    if (name.trim().isEmpty) return;
    await _firestore.collection('settings').doc('general').set({
      'universities': FieldValue.arrayUnion([name.trim()]),
    }, SetOptions(merge: true));

    if (url != null && url.isNotEmpty) {
      await _firestore.collection('universities').doc(name.trim()).set({
        'name': name.trim(),
        'url': url.trim(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> removeUniversity(String name) async {
    await _firestore.collection('settings').doc('general').update({
      'universities': FieldValue.arrayRemove([name]),
    });
    await _firestore.collection('universities').doc(name).delete();
  }

  Future<String?> getUniversityUrl(String universityName) async {
    if (universityName.isEmpty) return null;
    final doc = await _firestore
        .collection('universities')
        .doc(universityName)
        .get();
    if (doc.exists && doc.data() != null) {
      return doc.data()!['url'] as String?;
    }
    return null;
  }

  Future<void> addSpecialization(String name) async {
    if (name.trim().isEmpty) return;
    await _firestore.collection('settings').doc('general').set({
      'specializations': FieldValue.arrayUnion([name.trim()]),
    }, SetOptions(merge: true));
  }

  Future<void> removeSpecialization(String name) async {
    await _firestore.collection('settings').doc('general').update({
      'specializations': FieldValue.arrayRemove([name]),
    });
  }

  Stream<Map<String, List<String>>> getProblemPermissions() {
    return _firestore
        .collection('settings')
        .doc('problem_permissions')
        .snapshots()
        .map((doc) {
          if (!doc.exists || doc.data() == null) return {};
          final data = doc.data()!;
          return data.map(
            (key, value) => MapEntry(key, List<String>.from(value)),
          );
        });
  }

  Future<void> updateProblemPermissions(String role, List<String> types) async {
    await _firestore.collection('settings').doc('problem_permissions').set({
      role: types,
    }, SetOptions(merge: true));
  }
}
