import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 2: Sign in with mobile-only role selector (Citizen or Ward Guard).
/// Web-only roles (admin, dept_staff, safety_officer) are directed to the Web Portal.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(text: 'ayesha.khan@example.pk');
  final _passwordController = TextEditingController(text: 'Citizen@123');
  String _selectedRole = 'citizen';
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRoleChanged(String role) {
    setState(() {
      _selectedRole = role;
      if (role == 'ward_guard') {
        _identifierController.text = 'worker.ali@punjab-ccs.demo';
        _passwordController.text = 'Worker@123';
      } else {
        _identifierController.text = 'ayesha.khan@example.pk';
        _passwordController.text = 'Citizen@123';
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final appState = AppStateScope.of(context);
    final user = await appState.authService.signIn(
      _identifierController.text.trim(),
      _passwordController.text,
      expectedRole: _selectedRole,
    );
    appState.currentUser = user;
    if (!mounted) return;
    setState(() => _submitting = false);
    appState.navigateBasedOnContext(context);
  }

  @override
  Widget build(BuildContext context) {
    final isWardGuard = _selectedRole == 'ward_guard';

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
                Text(
                  isWardGuard ? 'Ward Guard sign in' : 'Secure citizen account',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.punjabDeepGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isWardGuard
                      ? 'Sign in with your Ward Guard email/username and password.'
                      : 'Sign in using your registered mobile number or email.',
                  style: const TextStyle(fontSize: 13, color: AppTheme.muted),
                ),
                const SizedBox(height: 18),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                      value: 'citizen',
                      label: Text('Citizen'),
                      icon: Icon(Icons.person_outline),
                    ),
                    ButtonSegment<String>(
                      value: 'ward_guard',
                      label: Text('Ward Guard'),
                      icon: Icon(Icons.shield_outlined),
                    ),
                  ],
                  selected: {_selectedRole},
                  onSelectionChanged: (values) => _onRoleChanged(values.first),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _identifierController,
                  decoration: InputDecoration(
                    labelText: isWardGuard ? 'Email or username' : 'Mobile number or email',
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (v) => Validators.requiredField(
                    v,
                    fieldName: isWardGuard ? 'Email or username' : 'Mobile or email',
                  ),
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
                  child: Text(
                    _submitting
                        ? 'Signing in...'
                        : (isWardGuard ? 'Sign in as Ward Guard' : 'Sign in as Citizen'),
                  ),
                ),
                const SizedBox(height: 14),
                if (!isWardGuard)
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.registration),
                    child: const Text('New citizen? Create an account'),
                  )
                else
                  const Text(
                    'Ward Guard accounts are managed by Admin. Staff & Admins use the Web Portal.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
