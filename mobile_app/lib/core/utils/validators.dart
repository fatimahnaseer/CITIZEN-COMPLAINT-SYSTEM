/// Reusable form validation helpers shared across Auth & Complaint screens.
class Validators {
  static final RegExp _emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w{2,}$');
  static final RegExp _pkPhoneRegex = RegExp(r'^(?:\+92|0)?3\d{2}-?\d{7}$');
  static final RegExp _cnicRegex = RegExp(r'^\d{5}-\d{7}-\d$');
  static final RegExp _otpRegex = RegExp(r'^\d{6}$');

  static String? requiredField(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email address is required.';
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email address.';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Mobile number is required.';
    if (!_pkPhoneRegex.hasMatch(value.trim())) {
      return 'Use Pakistani format e.g. 0300-1234567';
    }
    return null;
  }

  static String? testCnic(String? value) {
    if (value == null || value.trim().isEmpty) return 'Test CNIC is required.';
    if (!_cnicRegex.hasMatch(value.trim())) {
      return 'Use format XXXXX-XXXXXXX-X (test data only)';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    return null;
  }

  static String? otp(String? value) {
    if (value == null || !_otpRegex.hasMatch(value.trim())) {
      return 'Enter the 6-digit demo OTP (123456).';
    }
    return null;
  }
}
