// ignore_for_file: prefer_const_constructors
import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('CleanupResult', () {
    test('can be instantiated', () {
      expect(
        CleanupResult(
          success: true,
          bytesFreed: 1000,
          itemsCleaned: 5,
          duration: Duration(seconds: 1),
          errors: const [],
        ),
        isNotNull,
      );
    });

    test('failure factory creates failed result', () {
      final result = CleanupResult.failure('Something went wrong');

      expect(result.success, isFalse);
      expect(result.bytesFreed, equals(0));
      expect(result.itemsCleaned, equals(0));
      expect(result.errors, equals(['Something went wrong']));
    });

    test('empty factory creates successful empty result', () {
      final result = CleanupResult.empty();

      expect(result.success, isTrue);
      expect(result.bytesFreed, equals(0));
      expect(result.itemsCleaned, equals(0));
      expect(result.errors, isEmpty);
    });

    test('hasErrors returns true when errors exist', () {
      final result = CleanupResult(
        success: false,
        bytesFreed: 0,
        itemsCleaned: 0,
        duration: Duration.zero,
        errors: const ['Error 1'],
      );

      expect(result.hasErrors, isTrue);
    });

    test('hasErrors returns false when no errors', () {
      final result = CleanupResult(
        success: true,
        bytesFreed: 1000,
        itemsCleaned: 5,
        duration: Duration(seconds: 1),
        errors: const [],
      );

      expect(result.hasErrors, isFalse);
    });

    test(
      'isPartialSuccess returns true when some items cleaned with errors',
      () {
        final result = CleanupResult(
          success: false,
          bytesFreed: 500,
          itemsCleaned: 3,
          duration: Duration(seconds: 1),
          errors: const ['Error 1'],
        );

        expect(result.isPartialSuccess, isTrue);
      },
    );

    test('isPartialSuccess returns false when no items cleaned', () {
      final result = CleanupResult(
        success: false,
        bytesFreed: 0,
        itemsCleaned: 0,
        duration: Duration.zero,
        errors: const ['Error 1'],
      );

      expect(result.isPartialSuccess, isFalse);
    });

    test('supports value equality', () {
      final result1 = CleanupResult(
        success: true,
        bytesFreed: 1000,
        itemsCleaned: 5,
        duration: Duration(seconds: 1),
        errors: const [],
      );
      final result2 = CleanupResult(
        success: true,
        bytesFreed: 1000,
        itemsCleaned: 5,
        duration: Duration(seconds: 1),
        errors: const [],
      );
      final result3 = CleanupResult(
        success: false,
        bytesFreed: 1000,
        itemsCleaned: 5,
        duration: Duration(seconds: 1),
        errors: const [],
      );

      expect(result1, equals(result2));
      expect(result1, isNot(equals(result3)));
    });
  });
}
