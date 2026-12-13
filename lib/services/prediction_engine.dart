import '../data/models/mark_threshold.dart';

class TargetPrediction {
  final double targetPercent;
  final int classesRequired;
  final int maxFutureAbsences;
  final double? maxPossibleAttendance;
  final bool isAchievable;
  final String explanation;

  const TargetPrediction({
    required this.targetPercent,
    required this.classesRequired,
    required this.maxFutureAbsences,
    required this.maxPossibleAttendance,
    required this.isAchievable,
    required this.explanation,
  });
}

class MarksMilestonePrediction {
  final int currentMarks;
  final int? nextMarks;
  final double? nextThresholdPercent;
  final int classesRequiredForNext;
  final bool isReachable;
  final String message;

  const MarksMilestonePrediction({
    required this.currentMarks,
    required this.nextMarks,
    required this.nextThresholdPercent,
    required this.classesRequiredForNext,
    required this.isReachable,
    required this.message,
  });
}

class PredictionEngine {
  const PredictionEngine._();

  static TargetPrediction predictForTarget({
    required int present,
    required int absent,
    required int remainingEligible,
    required double targetPercent,
  }) {
    final d = present + absent;
    final r = remainingEligible < 0 ? 0 : remainingEligible;
    final t = (targetPercent / 100.0).clamp(0.0, 1.0);

    final double? maxPossible =
        (d + r) == 0 ? null : ((present + r) / (d + r)) * 100.0;

    if (targetPercent > 100.0) {
      return TargetPrediction(
        targetPercent: targetPercent,
        classesRequired: -1,
        maxFutureAbsences: 0,
        maxPossibleAttendance: maxPossible,
        isAchievable: false,
        explanation: 'Target above 100% is mathematically impossible.',
      );
    }

    if (t >= 1.0) {
      if (absent > 0) {
        return TargetPrediction(
          targetPercent: targetPercent,
          classesRequired: -1,
          maxFutureAbsences: 0,
          maxPossibleAttendance: maxPossible,
          isAchievable: false,
          explanation:
              '100% is unreachable because you already have $absent absence(s). Max possible is ${maxPossible?.toStringAsFixed(2) ?? "0.00"}%.',
        );
      }
      if (present == 0) {
        final achievable = r >= 1;
        return TargetPrediction(
          targetPercent: targetPercent,
          classesRequired: achievable ? 1 : -1,
          maxFutureAbsences: 0,
          maxPossibleAttendance: maxPossible,
          isAchievable: achievable,
          explanation: achievable
              ? 'Attend 1 class to reach 100%.'
              : 'No remaining classes to record 100% attendance.',
        );
      }
      return TargetPrediction(
        targetPercent: targetPercent,
        classesRequired: 0,
        maxFutureAbsences: 0,
        maxPossibleAttendance: maxPossible,
        isAchievable: true,
        explanation: 'You are at 100%. Do not miss any remaining class.',
      );
    }

    if (t <= 0.0) {
      return TargetPrediction(
        targetPercent: targetPercent,
        classesRequired: 0,
        maxFutureAbsences: r,
        maxPossibleAttendance: maxPossible,
        isAchievable: true,
        explanation: 'Target of 0% is already met.',
      );
    }

    // Required consecutive classes x: (P + x) / (D + x) >= T
    int requiredClasses = 0;
    if (d == 0) {
      requiredClasses = 1;
    } else if ((present / d) + 1e-12 < t) {
      final raw = (((t * d) - present) / (1.0 - t)) - 1e-9;
      requiredClasses = raw.ceil();
      if (requiredClasses < 0) requiredClasses = 0;
      // Verify against original inequality
      while (((present + requiredClasses) / (d + requiredClasses)) + 1e-12 < t) {
        requiredClasses++;
      }
    }

    final bool achievable =
        maxPossible != null && (maxPossible + 1e-9 >= targetPercent) && requiredClasses <= r;

    int maxAbsences = 0;
    if (achievable && (d + r) > 0) {
      final rawMaxAbs = (present + r - t * (d + r)).floor();
      maxAbsences = rawMaxAbs.clamp(0, r);
      // Verify resulting percentage if maxAbsences are missed and (r - maxAbsences) attended
      while (maxAbsences > 0) {
        final attended = r - maxAbsences;
        final pct = (present + attended) / (d + r);
        if (pct + 1e-12 >= t) break;
        maxAbsences--;
      }
    }

    final String explanation;
    if (!achievable) {
      final maxStr = maxPossible == null
          ? '0.00%'
          : '${maxPossible.toStringAsFixed(2)}%';
      explanation =
          'Target ${targetPercent.toStringAsFixed(0)}% is unreachable with $r remaining class(es). Max possible is $maxStr.';
    } else if (requiredClasses == 0) {
      explanation =
          'Target ${targetPercent.toStringAsFixed(0)}% achieved! You can miss up to $maxAbsences of $r remaining class(es).';
    } else {
      explanation =
          'Attend $requiredClasses consecutive class(es) to reach ${targetPercent.toStringAsFixed(0)}%. You can afford $maxAbsences absence(s) out of $r remaining.';
    }

    return TargetPrediction(
      targetPercent: targetPercent,
      classesRequired: achievable ? requiredClasses : -1,
      maxFutureAbsences: maxAbsences,
      maxPossibleAttendance: maxPossible,
      isAchievable: achievable,
      explanation: explanation,
    );
  }

  static MarksMilestonePrediction predictNextMarksMilestone({
    required int present,
    required int absent,
    required int remainingEligible,
    required List<MarkThreshold> thresholds,
  }) {
    final d = present + absent;
    final currentPct = d == 0 ? 0.0 : (present / d) * 100.0;
    final sortedAsc = [...thresholds]
      ..sort((a, b) => a.minPercentage.compareTo(b.minPercentage));

    int currentMarks = 0;
    MarkThreshold? nextThreshold;
    for (final th in sortedAsc) {
      if (d > 0 && currentPct + 1e-9 >= th.minPercentage) {
        currentMarks = th.marks;
      } else if (nextThreshold == null) {
        nextThreshold = th;
      }
    }

    if (nextThreshold == null) {
      return MarksMilestonePrediction(
        currentMarks: currentMarks,
        nextMarks: null,
        nextThresholdPercent: null,
        classesRequiredForNext: 0,
        isReachable: true,
        message: 'Maximum attendance marks ($currentMarks/5) achieved!',
      );
    }

    final pred = predictForTarget(
      present: present,
      absent: absent,
      remainingEligible: remainingEligible,
      targetPercent: nextThreshold.minPercentage,
    );

    if (!pred.isAchievable) {
      return MarksMilestonePrediction(
        currentMarks: currentMarks,
        nextMarks: nextThreshold.marks,
        nextThresholdPercent: nextThreshold.minPercentage,
        classesRequiredForNext: -1,
        isReachable: false,
        message:
            'Next milestone (${nextThreshold.marks} marks at ${nextThreshold.minPercentage.toStringAsFixed(0)}%) is unreachable.',
      );
    }

    return MarksMilestonePrediction(
      currentMarks: currentMarks,
      nextMarks: nextThreshold.marks,
      nextThresholdPercent: nextThreshold.minPercentage,
      classesRequiredForNext: pred.classesRequired,
      isReachable: true,
      message:
          'Attend ${pred.classesRequired} class(es) for ${nextThreshold.marks} marks (${nextThreshold.minPercentage.toStringAsFixed(0)}%).',
    );
  }
}
