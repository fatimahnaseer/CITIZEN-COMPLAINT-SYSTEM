import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/status_badge.dart';

/// Screen 15 of 22: Complaint progress timeline & notes.
class ComplaintProgressScreen extends StatelessWidget {
  const ComplaintProgressScreen({super.key});

  static const _stages = ['submitted', 'review', 'assigned', 'progress', 'resolved'];
  static const _stageLabels = ['Submitted', 'Under review', 'Assigned', 'Work in progress', 'Resolved'];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final complaint = appState.selectedComplaint ?? appState.myComplaints.first;
    final currentIdx = _stages.indexOf(complaint.status).clamp(0, _stages.length - 1);

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Complaint progress'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(complaint.reference,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.punjabGreen)),
                StatusBadge(status: complaint.status, label: complaint.statusDisplay),
              ],
            ),
            const SizedBox(height: 4),
            Text(complaint.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('${complaint.categoryDisplay} • ${complaint.departmentName}',
                style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
            const SizedBox(height: 18),

            // Timeline Stages
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Resolution Timeline', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  for (var i = 0; i < _stages.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            i <= currentIdx ? Icons.check_circle : Icons.radio_button_unchecked,
                            size: 20,
                            color: i <= currentIdx ? AppTheme.punjabGreen : Colors.grey,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _stageLabels[i],
                            style: TextStyle(
                              fontWeight: i == currentIdx ? FontWeight.w700 : FontWeight.w500,
                              color: i <= currentIdx ? AppTheme.ink : AppTheme.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Progress Notes
            const Text('Progress notes', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final note in complaint.progressNotes)
              Container(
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
                    Text('${note.authorName} • ${note.createdAt}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.muted)),
                    const SizedBox(height: 4),
                    Text(note.note, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.feedback),
              icon: const Icon(Icons.rate_review_outlined),
              label: const Text('Feedback & Reopen Request'),
            ),
          ],
        ),
      ),
    );
  }
}
