import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/otp_services.dart';

class OtpViewModel extends ChangeNotifier {
  final OtpService _service = OtpService();

  int seconds = 59;
  bool canResend = false;
  bool isVerifying = false;
  bool isResending = false;
  Timer? _timer;
  bool _disposed = false;

  void startTimer() {
    _timer?.cancel();
    seconds = 59;
    canResend = false;
    _safeNotify();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed) return timer.cancel();

      if (seconds > 0) {
        seconds--;
      } else {
        canResend = true;
        timer.cancel();
      }
      _safeNotify();
    });
  }

  Future<bool> verifyOtp(String email, String otp) async {
    if (otp.length < 4) return false;

    isVerifying = true;
    _safeNotify();

    try {
      final data = await _service.verifyOtp(email, otp);
      if (data["status"] == "success") {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_verified', true);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(" verifyOtp error: $e");
      return false;
    } finally {
      isVerifying = false;
      _safeNotify();
    }
  }

  Future<bool> resendOtp(String email) async {
    if (!canResend) return false;

    isResending = true;
    _safeNotify();

    try {
      final data = await _service.resendOtp(email);
      if (data["status"] == "success") {
        startTimer();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(" resendOtp error: $e");
      return false;
    } finally {
      isResending = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}