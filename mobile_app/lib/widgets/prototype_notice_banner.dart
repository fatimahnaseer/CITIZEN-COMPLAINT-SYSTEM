import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Clear prototype boundary notice (test NADRA/OTP, simulated dept, or advisory AI).
class PrototypeNoticeBanner extends StatelessWidget {
  final String text;
  final IconData icon;

  const PrototypeNoticeBanner({
    super.key,
    required this.text,
    this.icon = Icons.info_outline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.punjabGold.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.punjabGold.withOpacity(0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.punjabDeepGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: AppTheme.ink, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
