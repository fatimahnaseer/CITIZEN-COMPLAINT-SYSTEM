import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/routes/app_routes.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/prototype_notice_banner.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/step_progress_header.dart';

/// Screen 5 of 22: Verify your phone (Step 3 of 3 — Demo OTP: 123456).
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController(text: ApiConstants.demoOtpCode);

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await AppStateScope.of(context).authService.verifyDemoOtp(_otpController.text.trim());
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP. Enter demo code 123456.')),
      );
      return;
    }
    Navigator.pushNamed(context, AppRoutes.privacyConsent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'Verify Phone', showNotifications: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepProgressHeader(
                  currentStep: 3,
                  totalSteps: 3,
                  title: 'Verify your phone',
                  subtitle: 'Enter the 6-digit verification code sent to your mobile.',
                ),
                const SizedBox(height: 16),
                const PrototypeNoticeBanner(
                  text: 'Demo Mode: No SMS gateway is connected. Use Demo OTP: 123456.',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: '6-digit OTP code',
                    prefixIcon: Icon(Icons.sms_outlined),
                  ),
                  validator: Validators.otp,
                ),
                const SizedBox(height: 18),
                FilledButton(onPressed: _verify, child: const Text('Verify & Continue')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
