import 'package:attendra/data/models/mark_threshold.dart';
import 'package:attendra/services/prediction_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PredictionEngine', () {
    test('calculates required classes for 75/80/85/90/95 targets', () {
      // 15 present, 5 absent -> 75% currently
      final p80 = PredictionEngine.predictForTarget(
        present: 15,
        absent: 5,
        remainingEligible: 20,
        targetPercent: 80,
      );
      expect(p80.isAchievable, true);
      expect(p80.classesRequired, 5); // (15+5)/(20+5) = 20/25 = 80%

      final p90 = PredictionEngine.predictForTarget(
        present: 15,
        absent: 5,
        remainingEligible: 40,
        targetPercent: 90,
      );
      expect(p90.isAchievable, true);
      expect(p90.classesRequired, 30); // (15+30)/(20+30) = 45/50 = 90%
    });

    test('detects already achieved and computes max future absences', () {
      final pred = PredictionEngine.predictForTarget(
        present: 18,
        absent: 2,
        remainingEligible: 10,
        targetPercent: 75,
      );
      expect(pred.isAchievable, true);
      expect(pred.classesRequired, 0);
      // Total 30 classes; 75% of 30 = 22.5 -> need 23 present -> max 7 total absent -> 5 more absences
      expect(pred.maxFutureAbsences, 5);
    });

    test('detects impossible target and reports max possible', () {
      final pred = PredictionEngine.predictForTarget(
        present: 5,
        absent: 10,
        remainingEligible: 10,
        targetPercent: 75,
      );
      expect(pred.isAchievable, false);
      expect(pred.classesRequired, -1);
      expect(pred.maxPossibleAttendance, closeTo(60.0, 0.01));
    });

    test('handles zero denominator gracefully', () {
      final pred = PredictionEngine.predictForTarget(
        present: 0,
        absent: 0,
        remainingEligible: 10,
        targetPercent: 75,
      );
      expect(pred.isAchievable, true);
      expect(pred.classesRequired, 1);
    });

    test('predicts next marks milestone', () {
      final m = PredictionEngine.predictNextMarksMilestone(
        present: 16,
        absent: 4, // 80% -> 2 marks
        remainingEligible: 20,
        thresholds: MarkThreshold.defaults(),
      );
      expect(m.currentMarks, 2);
      expect(m.nextMarks, 3);
      expect(m.nextThresholdPercent, 85);
      expect(m.isReachable, true);
      expect(m.classesRequiredForNext, 7); // 23/27 = 85.18%
    });
  });
}
