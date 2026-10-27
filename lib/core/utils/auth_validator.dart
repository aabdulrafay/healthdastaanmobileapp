import 'package:flutter/foundation.dart';

/// Detailed breakdown of password security criteria.
@immutable
class PasswordValidationResult {
  const PasswordValidationResult({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasNumber,
    required this.hasSpecialChar,
  });

  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasNumber;
  final bool hasSpecialChar;

  /// True if all 5 clinical password complexity rules are satisfied.
  bool get isValid =>
      hasMinLength &&
      hasUppercase &&
      hasLowercase &&
      hasNumber &&
      hasSpecialChar;

  /// Visual score from 0.0 to 1.0 for password strength telemetry bar.
  double get score {
    var count = 0;
    if (hasMinLength) count++;
    if (hasUppercase) count++;
    if (hasLowercase) count++;
    if (hasNumber) count++;
    if (hasSpecialChar) count++;
    return count / 5.0;
  }

  /// Text representation for UI chip.
  String get strengthLabel {
    final s = score;
    if (s <= 0.4) return 'Weak';
    if (s <= 0.8) return 'Moderate';
    return 'Strong';
  }
}

/// Centralized security validation utility for patient authentication and registration.
class AuthValidator {
  const AuthValidator._();

  static final RegExp _emailRegExp = RegExp(
    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9-]+\.[a-zA-Z]+",
  );

  static final RegExp _pakistaniPhoneRegExp = RegExp(
    r'^(?:\+92|0092|92|0)?(3[0-9]{9})$',
  );

  static final RegExp _cnicRegExp = RegExp(
    r'^[0-9]{5}-[0-9]{7}-[0-9]{1}$',
  );

  /// Validates standard email address.
  static bool isValidEmail(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    return _emailRegExp.hasMatch(trimmed);
  }

  /// Validates Pakistani mobile phone number (+923..., 03..., 923...).
  static bool isValidPhone(String? value) {
    if (value == null) return false;
    final clean = value.replaceAll(RegExp(r'[\s\-]'), '');
    return _pakistaniPhoneRegExp.hasMatch(clean);
  }

  /// Normalizes Pakistani phone number into standard international format (+923001234567).
  static String? normalizePhone(String? value) {
    if (value == null) return null;
    final clean = value.replaceAll(RegExp(r'[\s\-]'), '');
    final match = _pakistaniPhoneRegExp.firstMatch(clean);
    if (match != null) {
      final subscriber = match.group(1);
      return '+92$subscriber';
    }
    return value.trim();
  }

  /// Validates CNIC format (13 digits or formatted 42101-1234567-1).
  static bool isValidCnic(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (_cnicRegExp.hasMatch(trimmed)) return true;
    final rawDigits = trimmed.replaceAll(RegExp(r'\D'), '');
    return rawDigits.length == 13;
  }

  /// Formats raw digits into standard Pakistani CNIC format (XXXXX-XXXXXXX-X).
  static String formatCnic(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 5) return digits;
    if (digits.length <= 12) {
      return '${digits.substring(0, 5)}-${digits.substring(5)}';
    }
    return '${digits.substring(0, 5)}-${digits.substring(5, 12)}-${digits.substring(12, 13)}';
  }

  /// Validates person name (only letters, spaces, hyphens; min 2 chars, max 50).
  static bool isValidName(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.length < 2 || trimmed.length > 50) return false;
    return RegExp(r"^[a-zA-Z\s\-']+$").hasMatch(trimmed);
  }

  /// Validates OTP code: exactly 6 numeric digits.
  static bool isValidOtp(String? value) {
    if (value == null) return false;
    return RegExp(r'^\d{6}$').hasMatch(value.trim());
  }

  /// Evaluates password strength criteria.
  static PasswordValidationResult validatePassword(String? password) {
    final pwd = password ?? '';
    return PasswordValidationResult(
      hasMinLength: pwd.length >= 8,
      hasUppercase: RegExp('[A-Z]').hasMatch(pwd),
      hasLowercase: RegExp('[a-z]').hasMatch(pwd),
      hasNumber: RegExp('[0-9]').hasMatch(pwd),
      hasSpecialChar: RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(pwd),
    );
  }
}
