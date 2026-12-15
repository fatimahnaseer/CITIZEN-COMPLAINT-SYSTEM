import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/routes/app_routes.dart';
import '../core/utils/validators.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/step_progress_header.dart';

/// Screen 9 of 22: Describe the issue (Complaint Step 1 of 4).
class ComplaintDetailsScreen extends StatefulWidget {
  const ComplaintDetailsScreen({super.key});

  @override
  State<ComplaintDetailsScreen> createState() => _ComplaintDetailsScreenState();
}

class _ComplaintDetailsScreenState extends State<ComplaintDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      _titleController = TextEditingController(text: appState.draftTitle);
      _descController = TextEditingController(text: appState.draftDescription);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _next() {
    if (!_formKey.currentState!.validate()) return;
    final appState = AppStateScope.of(context);
    appState.draftTitle = _titleController.text.trim();
    appState.draftDescription = _descController.text.trim();
    Navigator.pushNamed(context, AppRoutes.photoUpload);
  }

  void _saveDraft() {
    final appState = AppStateScope.of(context);
    appState.draftTitle = _titleController.text.trim();
    appState.draftDescription = _descController.text.trim();
    appState.saveCurrentAsDraft();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to complaint drafts.')));
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Complaint Details'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StepProgressHeader(
                  currentStep: 1,
                  totalSteps: 4,
                  title: 'Describe the issue',
                  subtitle: 'Category: ${AppCategories.labelFor(appState.draftCategory)}',
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Complaint title (e.g. Deep pothole on Link Road)'),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Complaint title'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Detailed description',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => Validators.requiredField(v, fieldName: 'Description'),
                ),
                const SizedBox(height: 20),
                FilledButton(onPressed: _next, child: const Text('Continue to Photo Upload')),
                const SizedBox(height: 10),
                OutlinedButton(onPressed: _saveDraft, child: const Text('Save as Draft')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
