import 'dart:convert';
import 'mark_threshold.dart';

class AppSettings {
  final String id;
  final String themeMode; // light, dark, system
  final bool dailyReminderEnabled;
  final int dailyReminderHour;
  final int dailyReminderMinute;
  final bool lowAttendanceAlertEnabled;
  final bool eventReminderEnabled;
  final bool onboardingCompleted;
  final String? activeSessionId;
  final List<MarkThreshold> markThresholds;

  const AppSettings({
    this.id = 'default',
    this.themeMode = 'system',
    this.dailyReminderEnabled = true,
    this.dailyReminderHour = 22,
    this.dailyReminderMinute = 0,
    this.lowAttendanceAlertEnabled = true,
    this.eventReminderEnabled = true,
    this.onboardingCompleted = false,
    this.activeSessionId,
    List<MarkThreshold>? markThresholds,
  }) : markThresholds = markThresholds ?? const [
          MarkThreshold(minPercentage: 95, marks: 5),
          MarkThreshold(minPercentage: 90, marks: 4),
          MarkThreshold(minPercentage: 85, marks: 3),
          MarkThreshold(minPercentage: 80, marks: 2),
          MarkThreshold(minPercentage: 75, marks: 1),
        ];

  Map<String, dynamic> toMap() => {
        'id': id,
        'theme_mode': themeMode,
        'daily_reminder_enabled': dailyReminderEnabled ? 1 : 0,
        'daily_reminder_hour': dailyReminderHour,
        'daily_reminder_minute': dailyReminderMinute,
        'low_attendance_alert_enabled': lowAttendanceAlertEnabled ? 1 : 0,
        'event_reminder_enabled': eventReminderEnabled ? 1 : 0,
        'onboarding_completed': onboardingCompleted ? 1 : 0,
        'active_session_id': activeSessionId,
        'mark_thresholds_json':
            jsonEncode(markThresholds.map((e) => e.toMap()).toList()),
      };

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    final jsonStr = map['mark_thresholds_json'] as String?;
    List<MarkThreshold> thresholds = MarkThreshold.defaults();
    if (jsonStr != null && jsonStr.isNotEmpty) {
      final decoded = jsonDecode(jsonStr) as List;
      thresholds = decoded
          .map((e) => MarkThreshold.fromMap(e as Map<String, dynamic>))
          .toList();
    }
    return AppSettings(
      id: map['id'] as String,
      themeMode: (map['theme_mode'] as String?) ?? 'system',
      dailyReminderEnabled: (map['daily_reminder_enabled'] as int?) == 1,
      dailyReminderHour: (map['daily_reminder_hour'] as int?) ?? 22,
      dailyReminderMinute: (map['daily_reminder_minute'] as int?) ?? 0,
      lowAttendanceAlertEnabled:
          (map['low_attendance_alert_enabled'] as int?) == 1,
      eventReminderEnabled: (map['event_reminder_enabled'] as int?) == 1,
      onboardingCompleted: (map['onboarding_completed'] as int?) == 1,
      activeSessionId: map['active_session_id'] as String?,
      markThresholds: thresholds,
    );
  }

  AppSettings copyWith({
    String? themeMode,
    bool? dailyReminderEnabled,
    int? dailyReminderHour,
    int? dailyReminderMinute,
    bool? lowAttendanceAlertEnabled,
    bool? eventReminderEnabled,
    bool? onboardingCompleted,
    String? activeSessionId,
    List<MarkThreshold>? markThresholds,
  }) {
    return AppSettings(
      id: id,
      themeMode: themeMode ?? this.themeMode,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
      dailyReminderMinute: dailyReminderMinute ?? this.dailyReminderMinute,
      lowAttendanceAlertEnabled:
          lowAttendanceAlertEnabled ?? this.lowAttendanceAlertEnabled,
      eventReminderEnabled: eventReminderEnabled ?? this.eventReminderEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      activeSessionId: activeSessionId ?? this.activeSessionId,
      markThresholds: markThresholds ?? this.markThresholds,
    );
  }
}
