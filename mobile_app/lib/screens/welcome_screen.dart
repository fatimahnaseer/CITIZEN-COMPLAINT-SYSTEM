import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../widgets/prototype_notice_banner.dart';

/// Screen 1 of 22: Welcome to Citizen Complaint System.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.punjabBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Container(
                width: 74,
                height: 74,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.punjabGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.location_city, color: AppTheme.punjabGold, size: 38),
              ),
              const SizedBox(height: 22),
              const Text(
                'Welcome to Citizen Complaint System',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.punjabDeepGreen,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'AI-powered civic complaint & resolution. A cleaner, safer and better Punjab starts with your voice.',
                style: TextStyle(fontSize: 15, color: AppTheme.muted, height: 1.45),
              ),
              const SizedBox(height: 20),
              _featureTile(Icons.report_problem_outlined, 'Report civic issues in 4 guided steps'),
              _featureTile(Icons.timeline_outlined, 'Track complaint progress & department updates'),
              _featureTile(Icons.translate_outlined, 'AI Civic Assistant in Urdu & English (Placeholder)'),
              const SizedBox(height: 16),
              const PrototypeNoticeBanner(
                text: 'FYP Prototype: Not an emergency response service. Simulated department data and test-only CNIC/OTP.',
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.signIn),
                child: const Text('Sign in'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.registration),
                child: const Text('Create your account'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _featureTile(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.punjabGreen, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: AppTheme.ink))),
        ],
      ),
    );
  }
}
