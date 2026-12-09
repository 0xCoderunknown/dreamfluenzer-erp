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
}
