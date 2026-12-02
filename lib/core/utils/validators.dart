class Validators {
  const Validators._();

  static final RegExp _email = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  static final RegExp _phone = RegExp(r'^[+0-9()\-\s]{7,30}$');

  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!_email.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone is required';
    if (!_phone.hasMatch(value.trim())) return 'Enter a valid phone number';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length > 120) return 'Full name is too long';
    return null;
  }

  /// Presentation-layer sanitation shared by sign-in and registration.
  static String normalizeEmail(String value) => value.trim().toLowerCase();

  /// 0 = empty, 1 = too short, 2 = fair, 3 = good, 4 = strong.
  static int passwordStrength(String? value) {
    if (value == null || value.isEmpty) return 0;
    if (value.length < 8) return 1;
    final hasCase =
        value.contains(RegExp(r'[a-z]')) && value.contains(RegExp(r'[A-Z]'));
    final hasDigit = value.contains(RegExp(r'\d'));
    final hasSymbol = value.contains(RegExp(r'[^A-Za-z0-9]'));
    if (hasCase && hasDigit && hasSymbol && value.length >= 12) return 4;
    if ((hasCase && hasDigit) || (hasDigit && hasSymbol)) return 3;
    return 2;
  }
}
