import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';
import '../widgets/step_progress_header.dart';

/// Screen 10 of 22: Add a photo (Complaint Step 2 of 4).
class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key});

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  String _selectedPhoto = '';

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Add a Photo'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepProgressHeader(
                currentStep: 2,
                totalSteps: 4,
                title: 'Add a photo',
                subtitle: 'Upload JPG or PNG • Maximum 10 MB (optional)',
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedPhoto.isEmpty ? Icons.add_a_photo_outlined : Icons.check_circle,
                      size: 48,
                      color: AppTheme.punjabGreen,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _selectedPhoto.isEmpty ? 'No photo selected yet' : 'Selected: $_selectedPhoto (1.4 MB JPG)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _selectedPhoto = 'evidence_punjab_issue.jpg');
                        appState.draftPhotoName = _selectedPhoto;
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Choose Sample Photo from Device'),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  appState.draftPhotoName = _selectedPhoto;
                  Navigator.pushNamed(context, AppRoutes.location);
                },
                child: const Text('Continue to Location'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  appState.draftPhotoName = '';
                  Navigator.pushNamed(context, AppRoutes.location);
                },
                child: const Text('Skip photo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
