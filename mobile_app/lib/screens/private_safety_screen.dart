import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/prototype_notice_banner.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 18 of 22: Private women safety report (restricted access, isolated from general dashboards).
class PrivateSafetyScreen extends StatefulWidget {
  const PrivateSafetyScreen({super.key});

  @override
  State<PrivateSafetyScreen> createState() => _PrivateSafetyScreenState();
}

class _PrivateSafetyScreenState extends State<PrivateSafetyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _summaryController = TextEditingController();
  final _locationController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _summaryController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submitPrivateReport() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final appState = AppStateScope.of(context);
    appState.draftCategory = 'womens_safety';
    appState.draftTitle = 'Confidential Women Safety Report';
    appState.draftDescription = _summaryController.text.trim();
    appState.draftAddress = _locationController.text.trim();
    appState.draftIsPrivate = true;
    await appState.submitWizardComplaint();
    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.pushReplacementNamed(context, AppRoutes.complaintSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'Private Women Safety', showNotifications: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Private women safety report',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Colors.deepPurple.shade800),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Restricted access • Excluded from public dashboards, heatmaps & AI chatbot responses.',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
                const SizedBox(height: 14),
                const PrototypeNoticeBanner(
                  icon: Icons.lock_outline,
                  text: 'For immediate life-threatening emergencies, call 15 / 1122 directly. This platform is not an emergency service.',
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _summaryController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Describe only what feels safe to share',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Description'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(labelText: 'Private location / landmark'),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Location'),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.deepPurple.shade700),
                  onPressed: _submitting ? null : _submitPrivateReport,
                  child: Text(_submitting ? 'Submitting securely...' : 'Submit Confidential Report'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
