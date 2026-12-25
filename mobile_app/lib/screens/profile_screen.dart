import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/punjab_bottom_nav.dart';

/// Screen 19 of 22: Profile & settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final user = appState.currentUser;

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Profile & settings'),
      bottomNavigationBar: const PunjabBottomNav(currentIndex: 3),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppTheme.cardBorder),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppTheme.punjabGreen,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(user?.fullName ?? 'Citizen User', style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${user?.email ?? ""}\n${user?.district ?? "Lahore"} • ${user?.tehsil ?? ""}'),
                isThreeLine: true,
              ),
            ),
            const SizedBox(height: 14),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppTheme.cardBorder),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.badge_outlined, color: AppTheme.punjabGreen),
                    title: const Text('Test CNIC (Masked)'),
                    subtitle: Text(user?.cnicTestMasked ?? '35202-*******-1'),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.translate, color: AppTheme.punjabGreen),
                    title: const Text('Urdu Assistant Language (اردو)'),
                    value: appState.language == 'ur',
                    onChanged: (v) => appState.setLanguage(v ? 'ur' : 'en'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined, color: AppTheme.punjabGreen),
                    title: const Text('Privacy & Consent Preferences'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, AppRoutes.privacyConsent),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                appState.signOut();
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.welcome, (_) => false);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
