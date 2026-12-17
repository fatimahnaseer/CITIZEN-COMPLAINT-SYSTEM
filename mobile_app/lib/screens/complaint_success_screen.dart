import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 13 of 22: Complaint submitted confirmation.
class ComplaintSuccessScreen extends StatelessWidget {
  const ComplaintSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final submitted = AppStateScope.of(context).lastSubmittedComplaint;
    final ref = submitted?.reference ?? 'CCS-2026-00482';

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Submitted', showNotifications: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.check_circle, size: 76, color: AppTheme.punjabGreen),
              const SizedBox(height: 16),
              const Text(
                'Complaint submitted',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.punjabDeepGreen),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your report has been registered and queued for department verification.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppTheme.muted),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Column(
                  children: [
                    const Text('Reference number', style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                    const SizedBox(height: 4),
                    Text(ref, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.punjabGreen)),
                    const SizedBox(height: 6),
                    const Text('Status: Submitted', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.complaintProgress),
                child: const Text('View complaint progress'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.citizenHome, (_) => false),
                child: const Text('Back to Citizen Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
