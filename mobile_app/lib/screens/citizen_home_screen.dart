import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/complaint_card.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/punjab_bottom_nav.dart';

/// Screen 7 of 22: Citizen home dashboard.
class CitizenHomeScreen extends StatelessWidget {
  const CitizenHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final userName = appState.currentUser?.fullName ?? 'Citizen';

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Citizen Complaint System'),
      bottomNavigationBar: const PunjabBottomNav(currentIndex: 0),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'Assalam-o-Alaikum, $userName',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.punjabDeepGreen),
            ),
            const SizedBox(height: 4),
            const Text('Welcome back • Report or track civic issues across Punjab',
                style: TextStyle(fontSize: 13, color: AppTheme.muted)),
            const SizedBox(height: 16),

            // KPI Summary Strip
            Row(
              children: [
                _statCard('Submitted', appState.submittedCount.toString(), AppTheme.punjabGold),
                const SizedBox(width: 10),
                _statCard('In progress', appState.inProgressCount.toString(), Colors.blue),
                const SizedBox(width: 10),
                _statCard('Resolved', appState.resolvedCount.toString(), AppTheme.punjabGreen),
              ],
            ),
            const SizedBox(height: 18),

            // Quick Actions
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.issueCategories),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Report a civic issue'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.savedDrafts),
                    icon: const Icon(Icons.drafts_outlined, size: 18),
                    label: Text('Drafts (${appState.savedDrafts.length})'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.privateSafety),
                    icon: const Icon(Icons.shield_outlined, size: 18, color: Colors.deepPurple),
                    label: const Text('Safety Report'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Complaints',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.myComplaints),
                  child: const Text('See all'),
                ),
              ],
            ),
            for (final c in appState.myComplaints.take(3))
              ComplaintCard(
                complaint: c,
                onTap: () {
                  appState.selectComplaint(c);
                  Navigator.pushNamed(context, AppRoutes.complaintProgress);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: accent)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
          ],
        ),
      ),
    );
  }
}
