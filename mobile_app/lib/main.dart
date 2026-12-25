import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'state/app_state.dart';

void main() {
  runApp(CitizenComplaintApp());
}

/// Root Flutter application wrapping all 22 approved Figma citizen screens.
class CitizenComplaintApp extends StatelessWidget {
  CitizenComplaintApp({super.key});

  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'Citizen Complaint System',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.welcome,
        routes: AppRoutes.routes,
      ),
    );
  }
}
