import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/auth/auth_repository.dart';
import '../models/user_model.dart';
import '../core/constants/enums.dart';
import 'dart:developer' as dev;

// Provide the repository
final authRepositoryProvider = Provider((ref) => AuthRepository());

final authControllerProvider =
    StateNotifierProvider<AuthController, AsyncValue<UserModel?>>((ref) {
      return AuthController(ref.watch(authRepositoryProvider));
    });

class AuthController extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _authRepository;

  AuthController(this._authRepository) : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    _authRepository.authStateChanges.listen(
      (user) async {
        dev.log(
          'AUTH_EVENT: User state changed: ${user?.email} (UID: ${user?.uid})',
        );

        if (user != null) {
          try {
            // Robust fetching with retry logic for Firestore eventual consistency/transient errors
            UserModel? userData;
            int attempts = 0;
            const maxAttempts = 5;

            while (userData == null && attempts < maxAttempts) {
              if (attempts > 0) {
                // Exponential backoff: 0.5s, 1s, 2s, 4s
                await Future.delayed(
                  Duration(milliseconds: 500 * (1 << (attempts - 1))),
                );
              }

              try {
                userData = await _authRepository.getCurrentUser();
              } catch (e) {
                dev.log('AUTH_WARN: Fetch attempt ${attempts + 1} failed: $e');
                if (attempts == maxAttempts - 1) {
                  dev.log(
                    'AUTH_ERROR: Using fallback user data due to unrecoverable error.',
                  );
                  // Create a temporary user to allow entry
                  userData = UserModel(
                    id: user.uid,
                    name: user.displayName ?? 'Unknown',
                    email: user.email ?? '',
                    phone: '',
                    role: UserRole.preparation, // Default safe role
                    createdAt: DateTime.now(),
                    baseSalary: 0.0,
                  );
                }
              }
              attempts++;
            }

            if (userData == null && user.email != null) {
              userData = await _authRepository.getUserByEmail(user.email!);
              if (userData != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .set(userData.copyWith(id: user.uid).toJson());
                userData = userData.copyWith(id: user.uid);
              }
            }

            if (userData != null) {
              state = AsyncValue.data(userData);
            } else {
              // Creation of bootstrap user
              final isBootstrapAdmin = user.email == 'admin@gmail.com';
              final newUser = UserModel(
                id: user.uid,
                name:
                    user.displayName ??
                    (isBootstrapAdmin ? 'المدير العام' : 'موظف جديد'),
                email: user.email ?? '',
                phone: '',
                role: isBootstrapAdmin ? UserRole.admin : UserRole.preparation,
                status: 'active',
                createdAt: DateTime.now(),
                baseSalary: 0.0,
              );

              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .set(newUser.toJson(), SetOptions(merge: true));

              state = AsyncValue.data(newUser);
            }
          } catch (e, stack) {
            dev.log(
              'AUTH_ERROR: Exception in auth listener: $e',
              error: e,
              stackTrace: stack,
            );
            // If first-time doc fetch fails (e.g. initial connection), don't stay in error if we can recover
            state = AsyncValue.error(e, stack);
          }
        } else {
          state = const AsyncValue.data(null);
        }
      },
      onError: (e, s) {
        state = AsyncValue.error(e, s);
      },
    );
  }

  void setDemoUser(UserModel user) {
    state = AsyncValue.data(user);
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await _authRepository.signIn(email, password);
    } catch (e) {
      state = const AsyncValue.data(null);
      rethrow;
    }
  }

  Future<void> signOut() async {
    // Optimistically clear the state to make UI react instantly
    state = const AsyncValue.data(null);
    try {
      await _authRepository.signOut();
      dev.log('AUTH_INFO: User logged out successfully');
    } catch (e) {
      dev.log('AUTH_ERROR: Error during sign out: $e');
    }
  }

  Future<void> resetPassword(String email) async {
    await _authRepository.resetPassword(email);
  }

  Future<void> completeOnboarding() async {
    final user = state.asData?.value;
    if (user != null) {
      final updatedUser = user.copyWith(hasCompletedOnboarding: true);
      state = AsyncValue.data(updatedUser);
      await FirebaseFirestore.instance.collection('users').doc(user.id).update({
        'hasCompletedOnboarding': true,
      });
    }
  }
}
