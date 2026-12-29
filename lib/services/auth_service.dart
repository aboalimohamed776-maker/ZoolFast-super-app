import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import '../models/models.dart';

/// Pure-Dart authentication, validation, hashing, and OTP policy engine.
///
/// NOTE: In v0.7.0 without a live cloud backend, OTP delivery and Google OAuth
/// token validation run locally with explicit labeling. Connecting Firebase Auth
/// or a custom HTTPS backend replaces the transport layer cleanly without
/// changing screen contracts.
class AuthService {
  const AuthService._();

  static const Duration otpExpiryDuration = Duration(minutes: 2);
  static const Duration otpResendCooldown = Duration(seconds: 30);
  static const int maxOtpAttempts = 5;

  static final Random _secureRandom = _createRandom();

  static Random _createRandom() {
    try {
      return Random.secure();
    } catch (_) {
      return Random();
    }
  }

  static String generateSalt([int length = 16]) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List<String>.generate(
      length,
      (_) => chars[_secureRandom.nextInt(chars.length)],
    ).join();
  }

  static String hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  static bool verifyPassword(String password, UserAccount account) {
    return hashPassword(password, account.salt) == account.passwordHash;
  }

  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  static String normalizePhone(String dialCode, String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final stripped = digits.startsWith('0') ? digits.substring(1) : digits;
    return '$dialCode$stripped';
  }

  static bool isValidPhoneDigits(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 7 && digits.length <= 12;
  }

  static String generateOtpCode() {
    final value = 100000 + _secureRandom.nextInt(900000);
    return value.toString();
  }

  static OtpChallenge createChallenge({
    required String target,
    required OtpChannel channel,
    DateTime? now,
    Duration expiry = otpExpiryDuration,
    Duration resendCooldown = otpResendCooldown,
  }) {
    final issuedAt = now ?? DateTime.now();
    return OtpChallenge(
      target: target.trim().toLowerCase(),
      channel: channel,
      code: generateOtpCode(),
      createdAt: issuedAt,
      expiresAt: issuedAt.add(expiry),
      resendAllowedAt: issuedAt.add(resendCooldown),
    );
  }

  static OtpVerifyResult verifyChallenge({
    required OtpChallenge? challenge,
    required String inputCode,
    DateTime? now,
  }) {
    if (challenge == null) {
      return OtpVerifyResult.notFound;
    }
    final checkTime = now ?? DateTime.now();
    if (challenge.consumed) {
      return OtpVerifyResult.alreadyUsed;
    }
    if (challenge.isExpiredAt(checkTime)) {
      return OtpVerifyResult.expired;
    }
    if (challenge.attempts >= maxOtpAttempts) {
      return OtpVerifyResult.tooManyAttempts;
    }
    challenge.attempts += 1;
    if (inputCode.trim() != challenge.code) {
      return OtpVerifyResult.invalidCode;
    }
    challenge.consumed = true;
    return OtpVerifyResult.success;
  }
}

enum OtpVerifyResult {
  success('تم التحقق بنجاح'),
  notFound('لا يوجد رمز تحقق نشط — اطلب رمزاً جديداً'),
  alreadyUsed('تم استخدام هذا الرمز مسبقاً — اطلب رمزاً جديداً'),
  expired('انتهت صلاحية الرمز — اطلب رمزاً جديداً'),
  tooManyAttempts('تجاوزت الحد المسموح للمحاولات — اطلب رمزاً جديداً'),
  invalidCode('رمز التحقق غير صحيح');

  const OtpVerifyResult(this.message);
  final String message;
}
