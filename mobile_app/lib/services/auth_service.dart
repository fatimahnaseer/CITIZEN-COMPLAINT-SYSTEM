import '../core/constants/app_constants.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'mock_data_service.dart';

/// Handles registration, test CNIC/OTP steps, login, password reset, and profile updates.
class AuthService {
  final ApiClient apiClient;

  AuthService(this.apiClient);

  Future<UserModel> signIn(String identifier, String password) async {
    final res = await apiClient.post('/auth/login/', {
      'identifier': identifier,
      'password': password,
    });
    if (res != null && res['token'] != null) {
      apiClient.authToken = res['token'] as String;
      return UserModel.fromJson(Map<String, dynamic>.from(res['user']));
    }
    return MockDataService.demoUser();
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
  }) async {
    final res = await apiClient.post('/auth/register/', {
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'password': password,
      'confirm_password': confirmPassword,
    });
    if (res != null && res['token'] != null) {
      apiClient.authToken = res['token'] as String;
      return UserModel.fromJson(Map<String, dynamic>.from(res['user']));
    }
    return MockDataService.demoUser().copyWith(fullName: fullName);
  }

  Future<UserModel?> saveTestCnic({
    required String cnic,
    required String district,
    required String tehsil,
  }) async {
    final res = await apiClient.post('/auth/cnic/', {
      'cnic': cnic,
      'district': district,
      'tehsil': tehsil,
    });
    if (res != null && res['user'] != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(res['user']));
    }
    return null;
  }

  Future<bool> verifyDemoOtp(String otpCode) async {
    final res = await apiClient.post('/auth/verify-otp/', {'otp_code': otpCode});
    if (res != null) return true;
    return otpCode == ApiConstants.demoOtpCode;
  }

  Future<void> savePrivacyConsent({required bool privacyAccepted, required bool gpsAccepted}) async {
    await apiClient.post('/auth/consent/', {
      'privacy_consent_accepted': privacyAccepted,
      'gps_consent_accepted': gpsAccepted,
    });
  }

  Future<bool> resetPasswordDemo({
    required String identifier,
    required String code,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final res = await apiClient.post('/auth/forgot-password/', {
      'identifier': identifier,
      'verification_code': code,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
    });
    if (res != null) return true;
    return code == ApiConstants.demoOtpCode;
  }
}
