import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/step_progress_header.dart';

/// Screen 11 of 22: Confirm issue location (Complaint Step 3 of 4).
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _addressController = TextEditingController(text: AppStateScope.of(context).draftAddress);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    AppStateScope.of(context).draftAddress = _addressController.text.trim();
    Navigator.pushNamed(context, AppRoutes.complaintReview);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'Confirm Location'),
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
                  totalSteps: 4,
                  title: 'Confirm issue location',
                  subtitle: 'Use sample GPS coordinates or enter the street address manually.',
                ),
                const SizedBox(height: 16),
                Container(
                  height: 140,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4EFE7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on, size: 34, color: AppTheme.punjabGreen),
                      SizedBox(height: 4),
                      Text('Map Pin Preview • Lahore (31.4839, 74.3257)', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    _addressController.text = 'Model Town Link Road, Ward 12, Lahore';
                  },
                  icon: const Icon(Icons.my_location),
                  label: const Text('Use current GPS location (Demo)'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Street address / landmark'),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Location address'),
                ),
                const SizedBox(height: 22),
                FilledButton(onPressed: _confirm, child: const Text('Review Complaint')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
