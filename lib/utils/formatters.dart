import 'package:intl/intl.dart';

/// Shared, pre-allocated currency and date formatters.
/// Avoids recreating `NumberFormat` / `DateFormat` instances inside `build()`.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat inrCurrency = NumberFormat.decimalPattern('en_IN');
  static final DateFormat shortDate = DateFormat('dd MMM');
  static final DateFormat mediumDate = DateFormat('dd MMM yyyy');
  static final DateFormat fullDate = DateFormat('dd MMMM yyyy');
  static final DateFormat dateTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat monthOnly = DateFormat('MMM');

  /// Formats an amount using Indian numbering (e.g. `₹1,25,000`).
  static String inr(num amount) => '₹${inrCurrency.format(amount)}';

  /// Returns a safe uppercase first character, or `'?'` if [text] is blank.
  static String initial(String text) {
    final trimmed = text.trim();
    return trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
  }

  /// Returns up to 2 uppercase word initials, or `'?'` if [text] is blank.
  static String initials(String text) {
    final words = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    return words.isEmpty ? '?' : words;
  }
}
