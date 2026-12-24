import 'package:flutter/material.dart';

import '../../screens/ai_assistant_screen.dart';
import '../../screens/citizen_home_screen.dart';
import '../../screens/cnic_details_screen.dart';
import '../../screens/complaint_details_screen.dart';
import '../../screens/complaint_progress_screen.dart';
import '../../screens/complaint_review_screen.dart';
import '../../screens/complaint_success_screen.dart';
import '../../screens/feedback_screen.dart';
import '../../screens/forgot_password_screen.dart';
import '../../screens/issue_categories_screen.dart';
import '../../screens/location_screen.dart';
import '../../screens/my_complaints_screen.dart';
import '../../screens/notifications_screen.dart';
import '../../screens/otp_verification_screen.dart';
import '../../screens/photo_upload_screen.dart';
import '../../screens/privacy_consent_screen.dart';
import '../../screens/private_safety_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/registration_screen.dart';
import '../../screens/saved_drafts_screen.dart';
import '../../screens/sign_in_screen.dart';
import '../../screens/welcome_screen.dart';

/// Centralized named route table for all 22 citizen mobile screens.
class AppRoutes {
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String registration = '/registration';
  static const String cnicDetails = '/cnic-details';
  static const String otpVerification = '/otp-verification';
  static const String privacyConsent = '/privacy-consent';
  static const String citizenHome = '/citizen-home';
  static const String issueCategories = '/issue-categories';
  static const String complaintDetails = '/complaint-details';
  static const String photoUpload = '/photo-upload';
  static const String location = '/location';
  static const String complaintReview = '/complaint-review';
  static const String complaintSuccess = '/complaint-success';
  static const String myComplaints = '/my-complaints';
  static const String complaintProgress = '/complaint-progress';
  static const String notifications = '/notifications';
  static const String aiAssistant = '/ai-assistant';
  static const String privateSafety = '/private-safety';
  static const String profile = '/profile';
  static const String feedback = '/feedback';
  static const String forgotPassword = '/forgot-password';
  static const String savedDrafts = '/saved-drafts';

  static Map<String, WidgetBuilder> get routes => {
        welcome: (_) => const WelcomeScreen(),
        signIn: (_) => const SignInScreen(),
        registration: (_) => const RegistrationScreen(),
        cnicDetails: (_) => const CnicDetailsScreen(),
        otpVerification: (_) => const OtpVerificationScreen(),
        privacyConsent: (_) => const PrivacyConsentScreen(),
        citizenHome: (_) => const CitizenHomeScreen(),
        issueCategories: (_) => const IssueCategoriesScreen(),
        complaintDetails: (_) => const ComplaintDetailsScreen(),
        photoUpload: (_) => const PhotoUploadScreen(),
        location: (_) => const LocationScreen(),
        complaintReview: (_) => const ComplaintReviewScreen(),
        complaintSuccess: (_) => const ComplaintSuccessScreen(),
        myComplaints: (_) => const MyComplaintsScreen(),
        complaintProgress: (_) => const ComplaintProgressScreen(),
        notifications: (_) => const NotificationsScreen(),
        aiAssistant: (_) => const AiAssistantScreen(),
        privateSafety: (_) => const PrivateSafetyScreen(),
        profile: (_) => const ProfileScreen(),
        feedback: (_) => const FeedbackScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        savedDrafts: (_) => const SavedDraftsScreen(),
      };
}
