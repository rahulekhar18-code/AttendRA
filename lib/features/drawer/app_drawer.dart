import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../shared/providers/app_providers.dart';
import 'about_screen.dart';
import 'academic_calendar_screen.dart';
import 'app_settings_screen.dart';
import 'attendance_alerts_screen.dart';
import 'attendance_overview_screen.dart';
import 'export_screen.dart';
import 'notifications_settings_screen.dart';
import 'session_settings_screen.dart';
import 'subject_settings_screen.dart';
import 'timetable_editor_screen.dart';
import 'upcoming_events_screen.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    final session = data?.activeSession;
    final student = data?.studentProfile;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/attendra_icon.png',
                            width: 48,
                            height: 48,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                            ),
                            Text(
                              student?.name ?? 'Engineering Student',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (session != null) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _headerChip(
                          'Sem ${session.semester} (${session.section})',
                        ),
                        if (student?.batch != null &&
                            student!.batch.isNotEmpty)
                          _headerChip('Batch ${student.batch}'),
                        _headerChip(session.sessionName),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            _item(context, Icons.analytics_outlined, 'Attendance Overview',
                () => _push(context, const AttendanceOverviewScreen())),
            _item(context, Icons.event_available_outlined, 'Upcoming Events',
                () => _push(context, const UpcomingEventsScreen())),
            _item(context, Icons.warning_amber_outlined, 'Attendance Alerts',
                () => _push(context, const AttendanceAlertsScreen())),
            _item(context, Icons.notifications_outlined, 'Notifications',
                () => _push(context, const NotificationsSettingsScreen())),
            _item(context, Icons.palette_outlined, 'Theme Settings', () {
              Navigator.pop(context);
              _showThemeDialog(context, ref);
            }),
            const Divider(),
            _item(context, Icons.calendar_month_outlined, 'Academic Calendar',
                () => _push(context, const AcademicCalendarScreen())),
            _item(context, Icons.book_outlined, 'Subject Settings',
                () => _push(context, const SubjectSettingsScreen())),
            _item(context, Icons.grid_on_outlined, 'Timetable Settings',
                () => _push(context, const TimetableEditorScreen())),
            _item(context, Icons.school_outlined, 'Session Settings',
                () => _push(context, const SessionSettingsScreen())),
            const Divider(),
            _item(context, Icons.ios_share_outlined, 'Export Data',
                () => _push(context, const ExportScreen())),
            _item(context, Icons.tune_outlined, 'App Settings',
                () => _push(context, const AppSettingsScreen())),
            _item(context, Icons.info_outline, 'About AttendRA',
                () => _push(context, const AboutScreen())),
          ],
        ),
      ),
    );
  }

  Widget _headerChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _item(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 18),
        onTap: onTap,
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          final slide = Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ));
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final current =
        ref.read(appDataProvider).value?.settings.themeMode ?? 'system';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Theme Mode'),
        content: RadioGroup<String>(
          groupValue: current,
          onChanged: (val) {
            if (val != null) {
              final s = ref.read(appDataProvider).value?.settings;
              if (s != null) {
                ref
                    .read(appDataProvider.notifier)
                    .updateSettings(s.copyWith(themeMode: val));
              }
              Navigator.pop(context);
            }
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(value: 'light', title: Text('Light')),
              RadioListTile<String>(value: 'dark', title: Text('Dark')),
              RadioListTile<String>(value: 'system', title: Text('System')),
            ],
          ),
        ),
      ),
    );
  }
}
