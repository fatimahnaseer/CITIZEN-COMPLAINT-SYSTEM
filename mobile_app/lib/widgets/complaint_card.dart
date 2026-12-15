import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/complaint_model.dart';
import 'status_badge.dart';

/// Reusable card displaying a citizen complaint summary.
class ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final VoidCallback onTap;

  const ComplaintCard({super.key, required this.complaint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.cardBorder),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        complaint.reference,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.punjabGreen,
                          fontSize: 13,
                        ),
                      ),
                      if (complaint.isPrivate) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.lock_outline, size: 14, color: Colors.deepPurple),
                      ],
                    ],
                  ),
                  StatusBadge(status: complaint.status, label: complaint.statusDisplay),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                complaint.title,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppTheme.ink),
              ),
              const SizedBox(height: 4),
              Text(
                '${complaint.categoryDisplay} • ${complaint.address}',
                style: const TextStyle(fontSize: 12, color: AppTheme.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
