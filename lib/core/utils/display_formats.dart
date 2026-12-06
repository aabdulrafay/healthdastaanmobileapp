import 'package:intl/intl.dart';

/// Presentation formats. Keep API payloads independent of display values.
abstract final class DisplayFormats {
  static String cnic(String value) {
    final compact = value.replaceAll('-', '').trim();
    if (RegExp(r'^[0-9Xx*]{13}$').hasMatch(compact)) {
      final last = compact[12];
      if (RegExp(r'^[0-9]$').hasMatch(last)) return 'XXXXX-XXXXXXX-$last';
    }
    return 'XXXXX-XXXXXXX-X';
  }

  static String phone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (RegExp(r'^(92|0)3\d{9}$').hasMatch(digits)) {
      final suffix = digits.substring(digits.length - 2);
      return '+92 3XX XXXXX$suffix';
    }
    return 'XXXXXXXX';
  }

  static String date(String? value, String languageCode) {
    if (value == null) return '?';
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return '?';
    final date = value.length == 10
        ? parsed
        : parsed.toUtc().add(const Duration(hours: 5));
    return DateFormat('dd MMM yyyy', languageCode).format(date);
  }

  static String pakistanDateTime(DateTime instant, String languageCode) {
    final local = instant.toUtc().add(const Duration(hours: 5));
    return DateFormat('dd MMM yyyy, h:mm a', languageCode).format(local);
  }
}
