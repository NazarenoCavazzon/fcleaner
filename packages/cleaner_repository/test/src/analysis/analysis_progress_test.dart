// ignore_for_file: prefer_const_constructors
import 'package:cleaner_repository/src/analysis/analysis_progress.dart';
import 'package:test/test.dart';

void main() {
  group('AnalysisProgress', () {
    test('can be instantiated', () {
      expect(
        const AnalysisProgress(
          phase: AnalysisPhase.initializing,
          completedCategories: 0,
          totalCategories: 5,
          scannedItems: 0,
          currentCategory: null,
          elapsed: Duration.zero,
        ),
        isNotNull,
      );
    });

    group('percentage', () {
      test('calculates correctly', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: 2,
          totalCategories: 5,
          scannedItems: 10,
          currentCategory: 'Test',
          elapsed: Duration(seconds: 1),
        );

        expect(progress.percentage, equals(0.4));
      });

      test('returns 0 when totalCategories is 0', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.initializing,
          completedCategories: 0,
          totalCategories: 0,
          scannedItems: 0,
          currentCategory: null,
          elapsed: Duration.zero,
        );

        expect(progress.percentage, equals(0));
      });

      test('clamps to 0 when value is negative', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: -1,
          totalCategories: 5,
          scannedItems: 10,
          currentCategory: 'Test',
          elapsed: Duration(seconds: 1),
        );

        expect(progress.percentage, equals(0));
      });

      test('clamps to 1 when value exceeds 1', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: 10,
          totalCategories: 5,
          scannedItems: 10,
          currentCategory: 'Test',
          elapsed: Duration(seconds: 1),
        );

        expect(progress.percentage, equals(1));
      });
    });

    group('estimatedTimeRemaining', () {
      test('calculates remaining time', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: 5,
          totalCategories: 10,
          scannedItems: 100,
          currentCategory: 'Test',
          elapsed: Duration(seconds: 10),
        );

        // 50% done in 10 seconds = ~10 seconds remaining
        expect(progress.estimatedTimeRemaining?.inSeconds, closeTo(10, 1));
      });

      test('returns null when complete', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.complete,
          completedCategories: 10,
          totalCategories: 10,
          scannedItems: 200,
          currentCategory: null,
          elapsed: Duration(seconds: 20),
        );

        expect(progress.estimatedTimeRemaining, isNull);
      });

      test('returns null when not started', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.initializing,
          completedCategories: 0,
          totalCategories: 10,
          scannedItems: 0,
          currentCategory: null,
          elapsed: Duration.zero,
        );

        expect(progress.estimatedTimeRemaining, isNull);
      });
    });

    group('message', () {
      test('returns initializing message', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.initializing,
          completedCategories: 0,
          totalCategories: 0,
          scannedItems: 0,
          currentCategory: null,
          elapsed: Duration.zero,
        );

        expect(progress.message, equals('Initializing...'));
      });

      test('returns scanning system message', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.scanningSystem,
          completedCategories: 0,
          totalCategories: 0,
          scannedItems: 0,
          currentCategory: null,
          elapsed: Duration(seconds: 1),
        );

        expect(progress.message, equals('Scanning system information...'));
      });

      test('returns scanning categories message', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: 2,
          totalCategories: 5,
          scannedItems: 50,
          currentCategory: 'Browser Caches',
          elapsed: Duration(seconds: 5),
        );

        expect(
          progress.message,
          equals('Scanning Browser Caches (3/5)...'),
        );
      });

      test('returns scanning apps message', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.scanningApps,
          completedCategories: 5,
          totalCategories: 5,
          scannedItems: 100,
          currentCategory: null,
          elapsed: Duration(seconds: 10),
        );

        expect(progress.message, equals('Scanning installed applications...'));
      });

      test('returns complete message', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.complete,
          completedCategories: 5,
          totalCategories: 5,
          scannedItems: 200,
          currentCategory: null,
          elapsed: Duration(seconds: 20),
        );

        expect(progress.message, equals('Analysis complete'));
      });

      test('returns cancelled message', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.cancelled,
          completedCategories: 2,
          totalCategories: 5,
          scannedItems: 50,
          currentCategory: null,
          elapsed: Duration(seconds: 5),
        );

        expect(progress.message, equals('Analysis cancelled'));
      });
    });

    group('copyWith', () {
      test('updates specified fields', () {
        const progress = AnalysisProgress(
          phase: AnalysisPhase.initializing,
          completedCategories: 0,
          totalCategories: 5,
          scannedItems: 0,
          currentCategory: null,
          elapsed: Duration.zero,
        );

        final copy = progress.copyWith(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: 1,
          scannedItems: 10,
        );

        expect(copy.phase, equals(AnalysisPhase.scanningCategories));
        expect(copy.completedCategories, equals(1));
        expect(copy.scannedItems, equals(10));
        expect(copy.totalCategories, equals(5)); // unchanged
      });
    });

    test('supports value equality', () {
      const progress1 = AnalysisProgress(
        phase: AnalysisPhase.scanningCategories,
        completedCategories: 2,
        totalCategories: 5,
        scannedItems: 10,
        currentCategory: 'Test',
        elapsed: Duration(seconds: 1),
      );
      const progress2 = AnalysisProgress(
        phase: AnalysisPhase.scanningCategories,
        completedCategories: 2,
        totalCategories: 5,
        scannedItems: 10,
        currentCategory: 'Test',
        elapsed: Duration(seconds: 1),
      );
      const progress3 = AnalysisProgress(
        phase: AnalysisPhase.complete,
        completedCategories: 2,
        totalCategories: 5,
        scannedItems: 10,
        currentCategory: 'Test',
        elapsed: Duration(seconds: 1),
      );

      expect(progress1, equals(progress2));
      expect(progress1, isNot(equals(progress3)));
    });
  });

  group('AnalysisPhase', () {
    test('has all expected values', () {
      expect(AnalysisPhase.values, hasLength(7));
      expect(AnalysisPhase.values, contains(AnalysisPhase.initializing));
      expect(AnalysisPhase.values, contains(AnalysisPhase.scanningSystem));
      expect(AnalysisPhase.values, contains(AnalysisPhase.scanningCategories));
      expect(AnalysisPhase.values, contains(AnalysisPhase.scanningApps));
      expect(AnalysisPhase.values, contains(AnalysisPhase.processing));
      expect(AnalysisPhase.values, contains(AnalysisPhase.complete));
      expect(AnalysisPhase.values, contains(AnalysisPhase.cancelled));
    });
  });
}
