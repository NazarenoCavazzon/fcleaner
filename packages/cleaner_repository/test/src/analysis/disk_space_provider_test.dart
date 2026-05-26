// ignore_for_file: prefer_const_constructors
import 'package:cleaner_repository/src/analysis/analysis.dart';
import 'package:test/test.dart';

void main() {
  group('DiskSpaceInfo', () {
    test('can be instantiated', () {
      expect(
        const DiskSpaceInfo(totalBytes: 1000000, freeBytes: 500000),
        isNotNull,
      );
    });

    test('calculates usedBytes correctly', () {
      const info = DiskSpaceInfo(totalBytes: 1000000, freeBytes: 500000);
      expect(info.usedBytes, equals(500000));
    });

    test('calculates usagePercentage correctly', () {
      const info = DiskSpaceInfo(totalBytes: 1000000, freeBytes: 250000);
      expect(info.usagePercentage, equals(0.75));
    });

    test('usagePercentage returns 0 when totalBytes is 0', () {
      const info = DiskSpaceInfo(totalBytes: 0, freeBytes: 0);
      expect(info.usagePercentage, equals(0));
    });
  });

  group('defaultDiskSpaceProvider', () {
    test('returns zeros by default', () async {
      final info = await defaultDiskSpaceProvider();
      expect(info.totalBytes, equals(0));
      expect(info.freeBytes, equals(0));
    });
  });
}
