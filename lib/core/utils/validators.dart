class Validators {
  const Validators._();

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, fieldName: 'Email');
    if (requiredError != null) return requiredError;
    final pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!pattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? phone(String? value) {
    final requiredError = required(value, fieldName: 'Phone number');
    if (requiredError != null) return requiredError;
    final normalized = value!.replaceAll(RegExp(r'[\s()+-]'), '');
    if (normalized.length < 7 || normalized.length > 15 || int.tryParse(normalized) == null) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? password(String? value) {
    final requiredError = required(value, fieldName: 'Password');
    if (requiredError != null) return requiredError;
    if (value!.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? minLength(String? value, int length, String fieldName) {
    final requiredError = required(value, fieldName: fieldName);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < length) {
      return '$fieldName must be at least $length characters';
    }
    return null;
  }
}
