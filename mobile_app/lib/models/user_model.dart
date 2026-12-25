/// Citizen user profile model mapped to Django `/api/auth/profile/` JSON.
class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String role;
  final String cnicTestMasked;
  final String district;
  final String tehsil;
  final String preferredLanguage;
  final bool phoneVerified;
  final bool privacyConsentAccepted;
  final bool gpsConsentAccepted;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.cnicTestMasked,
    required this.district,
    required this.tehsil,
    required this.preferredLanguage,
    required this.phoneVerified,
    required this.privacyConsentAccepted,
    required this.gpsConsentAccepted,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 1,
      fullName: json['full_name'] ?? 'Ayesha Khan',
      email: json['email'] ?? 'ayesha.khan@example.pk',
      phoneNumber: json['phone_number'] ?? '03001234567',
      role: json['role'] ?? 'citizen',
      cnicTestMasked: json['cnic_test_masked'] ?? '35202-*******-1',
      district: json['district'] ?? 'Lahore',
      tehsil: json['tehsil'] ?? 'Model Town',
      preferredLanguage: json['preferred_language'] ?? 'en',
      phoneVerified: json['phone_verified'] ?? true,
      privacyConsentAccepted: json['privacy_consent_accepted'] ?? true,
      gpsConsentAccepted: json['gps_consent_accepted'] ?? true,
    );
  }

  UserModel copyWith({
    String? fullName,
    String? cnicTestMasked,
    String? district,
    String? tehsil,
    String? preferredLanguage,
    bool? phoneVerified,
    bool? privacyConsentAccepted,
    bool? gpsConsentAccepted,
  }) {
    return UserModel(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email,
      phoneNumber: phoneNumber,
      role: role,
      cnicTestMasked: cnicTestMasked ?? this.cnicTestMasked,
      district: district ?? this.district,
      tehsil: tehsil ?? this.tehsil,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      privacyConsentAccepted: privacyConsentAccepted ?? this.privacyConsentAccepted,
      gpsConsentAccepted: gpsConsentAccepted ?? this.gpsConsentAccepted,
    );
  }
}
