import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_controller.dart';
import '../../providers/feature_providers.dart';

final attendanceServiceProvider = Provider((ref) {
  final service = AttendanceService(ref);
  service.init();
  return service;
});

class AttendanceService {
  final Ref _ref;
  Timer? _heartbeatTimer;

  AttendanceService(this._ref);

  void init() {
    _ref.listen(authControllerProvider, (previous, next) {
      next.whenData((user) {
        if (user != null) {
          _startAttendanceLogic(user.id, user.name);
        } else {
          _stopAttendanceLogic();
        }
      });
    });
  }

  Future<void> _startAttendanceLogic(String userId, String userName) async {
    _stopAttendanceLogic(); // Clean up if any

    final repo = _ref.read(staffAttendanceRepositoryProvider);

    // 1. Reconcile previous sessions (Auto-checkout if disconnected > 1hr)
    await repo.reconcileAttendance(userId);

    // 2. Automatic Check-In
    try {
      final today = await repo.getTodayAttendance(userId);
      if (today == null) {
        await repo.checkIn(userId, userName);
      }
    } catch (e) {
      // Already checked in or other error, ignore in automatic mode
    }

    // 3. Start Heartbeat
    _heartbeatTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      repo.heartbeat(userId);
      repo.reconcileAttendance(userId);
    });

    // Initial heartbeat
    repo.heartbeat(userId);
  }

  void _stopAttendanceLogic() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }
}
