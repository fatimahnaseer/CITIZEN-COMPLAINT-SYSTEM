import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';

/// Shared Citizen Complaint System AppBar with optional notification bell shortcut.
class PunjabAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showNotifications;

  const PunjabAppBar({
    super.key,
    this.title = 'Citizen Complaint System',
    this.showNotifications = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: showNotifications
          ? [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
              ),
            ]
          : null,
    );
  }
}
