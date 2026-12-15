import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/complaint_card.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/punjab_bottom_nav.dart';

/// Screen 14 of 22: My complaints linked to the signed-in citizen account.
class MyComplaintsScreen extends StatefulWidget {
  const MyComplaintsScreen({super.key});

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final items = appState.myComplaints.where((c) {
      if (_statusFilter == 'all') return true;
      return c.status == _statusFilter;
    }).toList();

    return Scaffold(
      appBar: const PunjabAppBar(title: 'My complaints'),
      bottomNavigationBar: const PunjabBottomNav(currentIndex: 1),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Reports linked to your account',
              style: TextStyle(fontSize: 13, color: AppTheme.muted),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final entry in const {
                    'all': 'All',
                    'submitted': 'Submitted',
                    'review': 'Under review',
                    'assigned': 'Assigned',
                    'resolved': 'Resolved',
                  }.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(entry.value),
                        selected: _statusFilter == entry.key,
                        onSelected: (_) => setState(() => _statusFilter = entry.key),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final complaint in items)
              ComplaintCard(
                complaint: complaint,
                onTap: () {
                  appState.selectComplaint(complaint);
                  Navigator.pushNamed(context, AppRoutes.complaintProgress);
                },
              ),
          ],
        ),
      ),
    );
  }
}
