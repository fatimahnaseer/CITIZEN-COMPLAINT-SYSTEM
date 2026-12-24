import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 8 of 22: Choose issue category (9 civic categories).
class IssueCategoriesScreen extends StatelessWidget {
  const IssueCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Choose issue category'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'New complaint',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.punjabDeepGreen),
            ),
            const SizedBox(height: 4),
            const Text('Select the civic issue category that best matches your report.',
                style: TextStyle(fontSize: 13, color: AppTheme.muted)),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              itemCount: AppCategories.all.length,
              itemBuilder: (context, index) {
                final cat = AppCategories.all[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    appState.startNewComplaint(categoryKey: cat.key);
                    if (cat.isRestrictedSafety) {
                      Navigator.pushNamed(context, AppRoutes.privateSafety);
                    } else {
                      Navigator.pushNamed(context, AppRoutes.complaintDetails);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cat.isRestrictedSafety ? Colors.deepPurple.shade50 : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: cat.isRestrictedSafety ? Colors.deepPurple.shade200 : AppTheme.cardBorder,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          cat.icon,
                          size: 30,
                          color: cat.isRestrictedSafety ? Colors.deepPurple : AppTheme.punjabGreen,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat.label,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.ink),
                        ),
                        Text(
                          cat.urduLabel,
                          style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
