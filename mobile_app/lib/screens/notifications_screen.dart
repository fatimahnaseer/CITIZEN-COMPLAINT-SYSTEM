import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/punjab_app_bar.dart';

/// Screen 16 of 22: Notifications (read / unread history).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: const PunjabAppBar(title: 'Notifications', showNotifications: false),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appState.notifications.length,
          itemBuilder: (context, index) {
            final item = appState.notifications[index];
            return Card(
              elevation: 0,
              color: item.isRead ? Colors.white : const Color(0xFFEAF4EE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppTheme.cardBorder),
              ),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(
                  item.isRead ? Icons.notifications_none : Icons.notifications_active,
                  color: AppTheme.punjabGreen,
                ),
                title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('${item.message}\n${item.createdAt}', style: const TextStyle(fontSize: 12)),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: item.isRead ? 'Mark unread' : 'Mark read',
                  icon: Icon(item.isRead ? Icons.mark_email_unread_outlined : Icons.done_all, size: 20),
                  onPressed: () => appState.toggleNotificationRead(item.id),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
