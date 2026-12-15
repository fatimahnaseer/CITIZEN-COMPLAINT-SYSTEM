import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/prototype_notice_banner.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 21 of 22: Forgot password (simulated verification code reset).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _codeController = TextEditingController(text: ApiConstants.demoOtpCode);
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _codeController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await AppStateScope.of(context).authService.resetPasswordDemo(
          identifier: _identifierController.text.trim(),
          code: _codeController.text.trim(),
          newPassword: _newPassController.text,
          confirmPassword: _confirmPassController.text,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Password reset successfully. Please sign in.' : 'Invalid verification code.'),
      ),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'Forgot Password', showNotifications: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Forgot password',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.punjabDeepGreen),
                ),
                const SizedBox(height: 6),
                const Text('Recover account access using the simulated verification code.',
                    style: TextStyle(fontSize: 13, color: AppTheme.muted)),
                const SizedBox(height: 14),
                const PrototypeNoticeBanner(text: 'Demo Verification Code: 123456'),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _identifierController,
                  decoration: const InputDecoration(labelText: 'Registered mobile or email'),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Mobile or email'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _codeController,
                  decoration: const InputDecoration(labelText: 'Verification code'),
                  validator: Validators.otp,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _newPassController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'New password'),
                  validator: Validators.password,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmPassController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Confirm password'),
                  validator: (v) => v != _newPassController.text ? 'Passwords do not match.' : null,
                ),
                const SizedBox(height: 22),
                FilledButton(onPressed: _reset, child: const Text('Reset Password')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
