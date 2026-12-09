class Validators {
  Validators._();

  static final RegExp _stripPhoneChars = RegExp(r'[\s\-\(\)]');
  static final RegExp _phoneRegex = RegExp(r'^[0-9]{10}$');
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _igRegex = RegExp(
    r'^(?!.*\.\.)(?!^\.)(?!.*\.$)[a-zA-Z0-9._]+$',
  );
  static final RegExp _upiRegex = RegExp(r'^[\w.-]+@[\w.-]+$');

  /// Validates standard 10-digit Indian phone numbers
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Strip common formatting
    final cleanPhone = value.replaceAll(_stripPhoneChars, '');

    // If it starts with +91, remove it to check the core 10 digits
    String coreDigits = cleanPhone;
    if (cleanPhone.startsWith('+91')) {
      coreDigits = cleanPhone.substring(3);
    } else if (cleanPhone.startsWith('91') && cleanPhone.length == 12) {
      coreDigits = cleanPhone.substring(2);
    }

    // Final check: Must be exactly 10 digits now
    if (!_phoneRegex.hasMatch(coreDigits)) {
      return 'Enter a valid 10-digit number';
    }
    return null;
  }

  /// Validates standard email addresses
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// Hardened Instagram Handle Validation
  static String? validateInstagramHandle(String? value) {
    if (value == null || value.trim().isEmpty) return 'Handle is required';

    final trimmed = value.trim();
    final clean = trimmed.startsWith('@') ? trimmed.substring(1) : trimmed;

    if (clean.length > 30) return 'Max 30 characters';

    if (!_igRegex.hasMatch(clean)) {
      return 'Invalid handle format';
    }
    return null;
  }

  /// Validates standard UPI IDs
  static String? validateUpi(String? value) {
    if (value == null || value.trim().isEmpty) return null; // Optional field

    if (!_upiRegex.hasMatch(value.trim())) {
      return 'Enter a valid UPI ID (e.g. name@bank)';
    }
    return null;
  }

  /// Generic required field
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  /// central wrapper to make any standard formatted validator cleanly optional
  static String? Function(String?) optional(
    String? Function(String?) baseValidator,
  ) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return null;
      }
      return baseValidator(value);
    };
  }
}
