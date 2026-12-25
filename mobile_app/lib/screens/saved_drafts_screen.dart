import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 22 of 22: Saved complaint drafts.
class SavedDraftsScreen extends StatelessWidget {
  const SavedDraftsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final drafts = appState.savedDrafts;

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Saved complaint drafts'),
      body: SafeArea(
        child: drafts.isEmpty
            ? const Center(child: Text('No saved drafts yet.', style: TextStyle(color: AppTheme.muted)))
            : ListView.builder(
                padding: const EdgeInsets.all(18),
                itemCount: drafts.length,
                itemBuilder: (context, idx) {
                  final draft = drafts[idx];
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
                          Text(
                            AppCategories.labelFor(draft.category),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.punjabGreen),
                          ),
                          const SizedBox(height: 4),
                          Text(draft.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(draft.address, style: const TextStyle(fontSize: 12, color: AppTheme.muted)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: () {
                                    appState.loadDraftIntoWizard(draft);
                                    Navigator.pushNamed(context, AppRoutes.complaintDetails);
                                  },
                                  child: const Text('Resume Draft'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Delete draft',
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                onPressed: () => appState.deleteDraft(draft.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
