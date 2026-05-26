import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('ByteFormatter', () {
    group('format', () {
      test('returns 0 B for zero bytes', () {
        expect(ByteFormatter.format(0), equals('0 B'));
      });

      test('returns 0 B for negative bytes', () {
        expect(ByteFormatter.format(-100), equals('0 B'));
      });

      test('formats bytes correctly', () {
        expect(ByteFormatter.format(512), equals('512.00 B'));
      });

      test('formats KB correctly', () {
        expect(ByteFormatter.format(1024), equals('1.00 KB'));
      });

      test('formats MB correctly', () {
        expect(ByteFormatter.format(1024 * 1024), equals('1.00 MB'));
      });

      test('formats GB correctly', () {
        expect(ByteFormatter.format(1024 * 1024 * 1024), equals('1.00 GB'));
      });

      test('respects decimal parameter', () {
        expect(ByteFormatter.format(1536, decimals: 0), equals('2 KB'));
      });
    });

    group('formatShort', () {
      test('returns 0 B for zero bytes', () {
        expect(ByteFormatter.formatShort(0), equals('0 B'));
      });

      test('uses 0 decimals for large values', () {
        expect(ByteFormatter.formatShort(100 * 1024 * 1024), equals('100 MB'));
      });

      test('uses 1 decimal for medium values', () {
        expect(ByteFormatter.formatShort(10 * 1024 * 1024), equals('10.0 MB'));
      });

      test('uses 2 decimals for small values', () {
        expect(ByteFormatter.formatShort(1 * 1024 * 1024), equals('1.00 MB'));
      });
    });

    group('parseSize', () {
      test('parses bytes correctly', () {
        expect(ByteFormatter.parseSize('100 B'), equals(100));
      });

      test('parses KB correctly', () {
        expect(ByteFormatter.parseSize('1 KB'), equals(1024));
      });

      test('parses MB correctly', () {
        expect(ByteFormatter.parseSize('1 MB'), equals(1024 * 1024));
      });

      test('parses GB correctly', () {
        expect(ByteFormatter.parseSize('1 GB'), equals(1024 * 1024 * 1024));
      });

      test('parses decimal values correctly', () {
        expect(ByteFormatter.parseSize('1.5 MB'), equals(1572864));
      });

      test('returns 0 for invalid format', () {
        expect(ByteFormatter.parseSize('invalid'), equals(0));
      });

      test('handles whitespace', () {
        expect(ByteFormatter.parseSize('100   MB'), equals(104857600));
      });

      test('is case insensitive', () {
        expect(ByteFormatter.parseSize('1 mb'), equals(1048576));
      });
    });
  });
}
