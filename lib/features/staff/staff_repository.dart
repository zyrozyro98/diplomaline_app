import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../firebase_options.dart';
import '../../models/user_model.dart';

class StaffRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';

  Stream<List<UserModel>> getAllStaff() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList(),
        );
  }

  Future<void> updateSalary(String userId, double newSalary) async {
    await _firestore.collection(_collection).doc(userId).update({
      'baseSalary': newSalary,
    });
  }

  Future<void> updateStaff(UserModel user) async {
    await _firestore.collection(_collection).doc(user.id).update(user.toJson());
  }

  Future<void> deleteStaff(String userId) async {
    // Note: This only deletes the Firestore document.
    // Cleaning up Firebase Auth would require Firebase Admin SDK or a Cloud Function.
    await _firestore.collection(_collection).doc(userId).delete();
  }

  Stream<Map<String, int>> getStaffPerformance() {
    return _firestore
        .collection('tasks')
        .where('status', isEqualTo: 'completed')
        .snapshots()
        .map((snapshot) {
          final performance = <String, int>{};
          for (var doc in snapshot.docs) {
            final assignedTo = doc.data()['assignedTo'] as String?;
            if (assignedTo != null) {
              performance[assignedTo] = (performance[assignedTo] ?? 0) + 1;
            }
          }
          return performance;
        });
  }

  Future<void> addStaff(UserModel user, String password) async {
    try {
      // 1. Create a secondary Firebase App to create the user without logging out the admin
      // This is a common pattern for admin-side user creation in Flutter
      FirebaseApp secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // 2. Initialize Auth for the secondary app
      FirebaseAuth secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      // 3. Create the user in Authentication
      UserCredential credential = await secondaryAuth
          .createUserWithEmailAndPassword(
            email: user.email,
            password: password,
          );

      // 4. Update the user model with the real UID from Auth
      final updatedUser = user.copyWith(id: credential.user!.uid);

      // 5. Save the user document to Firestore
      await _firestore
          .collection(_collection)
          .doc(updatedUser.id)
          .set(updatedUser.toJson());

      // 6. Delete the secondary app instance to clean up
      await secondaryApp.delete();
    } catch (e) {
      print('Error in addStaff (Auth creation): $e');
      rethrow;
    }
  }
}
