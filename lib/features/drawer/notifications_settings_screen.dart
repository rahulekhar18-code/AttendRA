import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utilities/date_utils.dart';
import '../../services/notification_service.dart';
import '../../shared/providers/app_providers.dart';

class NotificationsSettingsScreen extends ConsumerWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appDataProvider).value?.settings;
    if (settings == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final timeStr = AppDateUtils.formatHourMinute12h(
      settings.dailyReminderHour,
      settings.dailyReminderMinute,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Daily Attendance Reminder'),
            subtitle: Text('Scheduled daily at $timeStr (suggested 10:00 PM)'),
            value: settings.dailyReminderEnabled,
            onChanged: (val) async {
              if (val) {
                await NotificationService.instance.requestPermissions();
              }
              await ref.read(appDataProvider.notifier).updateSettings(
                    settings.copyWith(dailyReminderEnabled: val),
                  );
            },
          ),
          ListTile(
            title: const Text('Reminder Time'),
            subtitle: Text(timeStr),
            trailing: const Icon(Icons.access_time),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: settings.dailyReminderHour,
                  minute: settings.dailyReminderMinute,
                ),
              );
              if (picked != null) {
                await ref.read(appDataProvider.notifier).updateSettings(
                      settings.copyWith(
                        dailyReminderHour: picked.hour,
                        dailyReminderMinute: picked.minute,
                      ),
                    );
              }
            },
          ),
          SwitchListTile(
            title: const Text('Low Attendance Alerts'),
            subtitle: const Text(
                'Notify when marking an absence drops a subject below target'),
            value: settings.lowAttendanceAlertEnabled,
            onChanged: (val) {
              ref.read(appDataProvider.notifier).updateSettings(
                    settings.copyWith(lowAttendanceAlertEnabled: val),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Upcoming Event & Holiday Reminders'),
            value: settings.eventReminderEnabled,
            onChanged: (val) {
              ref.read(appDataProvider.notifier).updateSettings(
                    settings.copyWith(eventReminderEnabled: val),
                  );
            },
          ),
          const Divider(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton.tonalIcon(
              onPressed: () async {
                await NotificationService.instance.sendTestNotification();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Test notification sent! Check your notification bar.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Send Test Notification Now'),
            ),
          ),
        ],
      ),
    );
  }
}
