import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 20 of 22: Feedback & reopen request.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  bool _resolvedConfirmed = false;
  bool _reopenRequested = true;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    AppStateScope.of(context).submitFeedback(
      resolvedConfirmed: _resolvedConfirmed,
      comment: _commentController.text.trim(),
      reopen: _reopenRequested,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_reopenRequested ? 'Reopen request submitted.' : 'Thank you for your feedback!'),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ref = AppStateScope.of(context).selectedComplaint?.reference ?? 'CCS-2026-00482';

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Feedback & Reopen'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Feedback for $ref',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.punjabDeepGreen),
            ),
            const SizedBox(height: 4),
            const Text('Tell us if the civic issue was fixed satisfactorily.',
                style: TextStyle(fontSize: 13, color: AppTheme.muted)),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Was the issue resolved properly?'),
              value: _resolvedConfirmed,
              onChanged: (v) => setState(() {
                _resolvedConfirmed = v;
                _reopenRequested = !v;
              }),
            ),
            SwitchListTile(
              title: const Text('Request reopening of this complaint'),
              value: _reopenRequested,
              onChanged: (v) => setState(() => _reopenRequested = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Your feedback / reason for reopening',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submit,
              child: Text(_reopenRequested ? 'Submit Reopen Request' : 'Submit Feedback'),
            ),
          ],
        ),
      ),
    );
  }
}
