import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/auth_repository.dart';
import '../models/user_model.dart';
import '../core/constants/enums.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository());

final authStateProvider = StreamProvider((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = FutureProvider<UserModel?>((ref) {
  return ref.watch(authRepositoryProvider).getCurrentUser();
});

// For demo purposes, a mock role provider
final mockRoleProvider = StateProvider<UserRole>((ref) => UserRole.admin);
