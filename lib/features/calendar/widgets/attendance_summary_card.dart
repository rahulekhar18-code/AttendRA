import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../../../services/attendance_engine.dart';

class AttendanceSummaryCard extends StatelessWidget {
  final AttendanceSummary summary;
  final String scopeLabel;
  final double minTarget;

  const AttendanceSummaryCard({
    super.key,
    required this.summary,
    required this.scopeLabel,
    required this.minTarget,
  });

  @override
  Widget build(BuildContext context) {
    final pct = summary.attendancePercentage;
    final Color pctColor;
    if (pct == null) {
      pctColor = Theme.of(context).colorScheme.onSurfaceVariant;
    } else if (pct >= minTarget) {
      pctColor = AppColors.present;
    } else if (pct >= minTarget - 5) {
      pctColor = AppColors.pending;
    } else {
      pctColor = AppColors.absent;
    }

    final targetProgress = pct == null ? 0.0 : (pct / 100.0).clamp(0.0, 1.0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.surface,
            pctColor.withValues(alpha: pct == null ? 0.04 : 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pct == null
              ? Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.6)
              : pctColor.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: pctColor.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: targetProgress),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, animProgress, _) {
                final animPct = animProgress * 100.0;
                return Row(
                  children: [
                    SizedBox(
                      width: 58,
                      height: 58,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: animProgress,
                            strokeWidth: 6.5,
                            strokeCap: StrokeCap.round,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(pctColor),
                          ),
                          Text(
                            pct == null ? '--' : '${animPct.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: pctColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scopeLabel,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            pct == null
                                ? 'No attendance data yet.'
                                : '${animPct.toStringAsFixed(2)}%',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: pctColor,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            'Target: ${minTarget.toInt()}% • Completeness: ${summary.recordCompleteness.toStringAsFixed(0)}%',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${summary.marks}/5',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const Text(
                            'MARKS',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _statTile(context, 'Scheduled', '${summary.scheduledByTimetable}',
                    Theme.of(context).colorScheme.onSurface),
                const SizedBox(width: 6),
                _statTile(context, 'Conducted', '${summary.conductedCount}',
                    AppColors.primary),
                const SizedBox(width: 6),
                _statTile(context, 'Present', '${summary.presentCount}',
                    AppColors.present),
                const SizedBox(width: 6),
                _statTile(context, 'Absent', '${summary.absentCount}',
                    AppColors.absent),
                const SizedBox(width: 6),
                _statTile(context, 'Pending', '${summary.pendingCount}',
                    AppColors.pending),
              ],
            ),
            if (summary.extraCount > 0 || summary.cancelledCount > 0) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  if (summary.extraCount > 0)
                    Text(
                      'Extra Lectures: ${summary.extraCount}   ',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.extra),
                    ),
                  if (summary.cancelledCount > 0)
                    Text(
                      'Cancelled: ${summary.cancelledCount}',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cancelled),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statTile(
      BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color.withValues(alpha: 0.20)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
