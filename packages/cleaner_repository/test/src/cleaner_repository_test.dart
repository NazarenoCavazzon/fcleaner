// ignore_for_file: prefer_const_constructors
import 'package:cleaner_repository/cleaner_repository.dart';
import 'package:test/test.dart';

void main() {
  group('CleanerRepositoryException', () {
    test('toString returns correct format', () {
      final exception = CleanerRepositoryException('test message');
      expect(
        exception.toString(),
        equals('CleanerRepositoryException: test message'),
      );
    });

    test('stores original error and stack trace', () {
      final error = Exception('original');
      final stackTrace = StackTrace.current;
      final exception = CleanerRepositoryException(
        'wrapped',
        originalError: error,
        stackTrace: stackTrace,
      );

      expect(exception.originalError, equals(error));
      expect(exception.stackTrace, equals(stackTrace));
    });
  });

  group('PermissionDeniedException', () {
    test('has correct message format', () {
      final exception = PermissionDeniedException('/test/path');
      expect(exception.message, equals('Permission denied: /test/path'));
      expect(exception.path, equals('/test/path'));
    });
  });

  group('SudoRequiredException', () {
    test('has correct message format', () {
      final exception = SudoRequiredException('clean system');
      expect(
        exception.message,
        equals('Sudo access required for: clean system'),
      );
      expect(exception.operation, equals('clean system'));
    });
  });
}
