import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 2 of 22: Sign in (Mobile number or email + password).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(text: 'ayesha.khan@example.pk');
  final _passwordController = TextEditingController(text: 'Citizen@123');
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final appState = AppStateScope.of(context);
    final user = await appState.authService.signIn(
      _identifierController.text.trim(),
      _passwordController.text,
    );
    appState.currentUser = user;
    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.citizenHome, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'Sign in', showNotifications: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Secure citizen account',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.punjabDeepGreen),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sign in using your registered mobile number or email.',
                  style: TextStyle(fontSize: 13, color: AppTheme.muted),
                ),
                const SizedBox(height: 22),
                TextFormField(
                  controller: _identifierController,
                  decoration: const InputDecoration(
                    labelText: 'Mobile number or email',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Mobile or email'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          onChanged: (v) => setState(() => _rememberMe = v ?? false),
                        ),
                        const Text('Remember me', style: TextStyle(fontSize: 13)),
                      ],
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.forgotPassword),
                      child: const Text('Forgot password?'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: Text(_submitting ? 'Signing in...' : 'Sign in'),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.registration),
                  child: const Text('New citizen? Create an account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
