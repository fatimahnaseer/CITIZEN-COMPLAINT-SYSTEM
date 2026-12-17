import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/prototype_notice_banner.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/step_progress_header.dart';

/// Screen 12 of 22: Review your complaint (Complaint Step 4 of 4).
class ComplaintReviewScreen extends StatefulWidget {
  const ComplaintReviewScreen({super.key});

  @override
  State<ComplaintReviewScreen> createState() => _ComplaintReviewScreenState();
}

class _ComplaintReviewScreenState extends State<ComplaintReviewScreen> {
  bool _acknowledged = false;
  bool _submitting = false;

  Future<void> _submit() async {
    if (!_acknowledged) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please acknowledge the false-report notice before submitting.')),
      );
      return;
    }
    setState(() => _submitting = true);
    await AppStateScope.of(context).submitWizardComplaint();
    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.complaintSuccess, (r) => r.settings.name == AppRoutes.citizenHome);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Review Complaint'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const StepProgressHeader(
              currentStep: 4,
              totalSteps: 4,
              title: 'Review your complaint',
              subtitle: 'Verify all details before submitting.',
            ),
            const SizedBox(height: 16),
            _summaryTile('Category', AppCategories.labelFor(appState.draftCategory)),
            _summaryTile('Title', appState.draftTitle.isEmpty ? 'Civic Issue Report' : appState.draftTitle),
            _summaryTile('Description', appState.draftDescription.isEmpty ? 'No description provided' : appState.draftDescription),
            _summaryTile('Photo', appState.draftPhotoName.isEmpty ? 'Skipped' : appState.draftPhotoName),
            _summaryTile('Location', appState.draftAddress),
            const SizedBox(height: 12),
            const PrototypeNoticeBanner(
              icon: Icons.gavel_outlined,
              text: 'False-report warning: Submitting intentionally false civic complaints may lead to account restriction.',
            ),
            CheckboxListTile(
              value: _acknowledged,
              onChanged: (v) => setState(() => _acknowledged = v ?? false),
              title: const Text('I confirm the above details are accurate to the best of my knowledge.',
                  style: TextStyle(fontSize: 13)),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: Text(_submitting ? 'Submitting...' : 'Submit Complaint'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.muted)),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 14, color: AppTheme.ink)),
        ],
      ),
    );
  }
}
