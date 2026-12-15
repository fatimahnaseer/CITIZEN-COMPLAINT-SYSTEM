import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 6 of 22: Privacy & consent.
class PrivacyConsentScreen extends StatefulWidget {
  const PrivacyConsentScreen({super.key});

  @override
  State<PrivacyConsentScreen> createState() => _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends State<PrivacyConsentScreen> {
  bool _acceptPrivacy = true;
  bool _acceptGps = true;

  Future<void> _continue() async {
    if (!_acceptPrivacy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the data privacy notice to continue.')),
      );
      return;
    }
    await AppStateScope.of(context).authService.savePrivacyConsent(
          privacyAccepted: _acceptPrivacy,
          gpsAccepted: _acceptGps,
        );
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.citizenHome, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PunjabAppBar(title: 'Privacy & Consent', showNotifications: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Privacy & consent',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.punjabDeepGreen),
            ),
            const SizedBox(height: 6),
            const Text('Review how your complaint data is protected before continuing.',
                style: TextStyle(fontSize: 13, color: AppTheme.muted)),
            const SizedBox(height: 16),
            _infoCard(
              'Account & Complaint Data',
              'Your account details, complaint descriptions, and uploaded photos are used strictly for civic resolution.',
            ),
            _infoCard(
              'Restricted Women Safety Reports',
              'Women safety complaints are automatically flagged private and excluded from public dashboards and AI chatbot responses.',
            ),
            CheckboxListTile(
              value: _acceptPrivacy,
              onChanged: (v) => setState(() => _acceptPrivacy = v ?? false),
              title: const Text('I accept the Citizen Complaint System privacy policy', style: TextStyle(fontSize: 14)),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            CheckboxListTile(
              value: _acceptGps,
              onChanged: (v) => setState(() => _acceptGps = v ?? false),
              title: const Text('Allow optional GPS location tagging for civic issues', style: TextStyle(fontSize: 14)),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _continue, child: const Text('Accept & Enter Home')),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String title, String body) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.punjabDeepGreen)),
            const SizedBox(height: 4),
            Text(body, style: const TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
