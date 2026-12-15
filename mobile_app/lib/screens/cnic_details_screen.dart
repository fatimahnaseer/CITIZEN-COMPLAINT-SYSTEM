import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/prototype_notice_banner.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/step_progress_header.dart';

/// Screen 4 of 22: CNIC information (Step 2 of 3 — TEST DATA ONLY, no live NADRA).
class CnicDetailsScreen extends StatefulWidget {
  const CnicDetailsScreen({super.key});

  @override
  State<CnicDetailsScreen> createState() => _CnicDetailsScreenState();
}

class _CnicDetailsScreenState extends State<CnicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cnicController = TextEditingController(text: '35202-1234567-1');
  String _selectedDistrict = 'Lahore';
  final _tehsilController = TextEditingController(text: 'Model Town');

  @override
  void dispose() {
    _cnicController.dispose();
    _tehsilController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final appState = AppStateScope.of(context);
    await appState.authService.saveTestCnic(
      cnic: _cnicController.text.trim(),
      district: _selectedDistrict,
      tehsil: _tehsilController.text.trim(),
    );
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.otpVerification);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'CNIC Information', showNotifications: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepProgressHeader(
                  currentStep: 2,
                  totalSteps: 3,
                  title: 'CNIC information',
                  subtitle: 'Regional mapping for Punjab district and tehsil.',
                ),
                const SizedBox(height: 16),
                const PrototypeNoticeBanner(
                  icon: Icons.warning_amber_rounded,
                  text: 'TEST DATA ONLY: No live NADRA connection. Do not enter sensitive real identity data.',
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _cnicController,
                  decoration: const InputDecoration(
                    labelText: 'Test CNIC number (XXXXX-XXXXXXX-X)',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: Validators.testCnic,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _selectedDistrict,
                  decoration: const InputDecoration(labelText: 'District'),
                  items: const [
                    DropdownMenuItem(value: 'Lahore', child: Text('Lahore')),
                    DropdownMenuItem(value: 'Rawalpindi', child: Text('Rawalpindi')),
                    DropdownMenuItem(value: 'Faisalabad', child: Text('Faisalabad')),
                    DropdownMenuItem(value: 'Multan', child: Text('Multan')),
                  ],
                  onChanged: (v) => setState(() => _selectedDistrict = v ?? 'Lahore'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _tehsilController,
                  decoration: const InputDecoration(labelText: 'Tehsil / Town'),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Tehsil / Town'),
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _submit, child: const Text('Continue to Phone Verification')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
