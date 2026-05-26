// ignore_for_file: prefer_const_constructors
import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('SystemInfo', () {
    test('can be instantiated', () {
      expect(
        SystemInfo(
          osVersion: '14.0',
          architecture: 'arm64',
          homeDirectory: '/Users/test',
          totalDiskSpace: 1000000,
          freeDiskSpace: 500000,
        ),
        isNotNull,
      );
    });

    test('calculates diskUsagePercentage correctly', () {
      final info = SystemInfo(
        osVersion: '14.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: 250,
      );

      expect(info.diskUsagePercentage, equals(0.75));
    });

    test('diskUsagePercentage returns 0 when totalDiskSpace is 0', () {
      final info = SystemInfo(
        osVersion: '14.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 0,
        freeDiskSpace: 0,
      );

      expect(info.diskUsagePercentage, equals(0));
    });

    test('diskUsagePercentage clamps to 0 when usage is negative', () {
      final info = SystemInfo(
        osVersion: '14.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: 2000, // More free than total
      );

      expect(info.diskUsagePercentage, equals(0));
    });

    test('diskUsagePercentage clamps to 1 when usage exceeds total', () {
      final info = SystemInfo(
        osVersion: '14.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: -500, // Negative free space
      );

      expect(info.diskUsagePercentage, equals(1));
    });

    test('isArm returns true for arm64', () {
      final info = SystemInfo(
        osVersion: '14.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: 500,
      );

      expect(info.isArm, isTrue);
    });

    test('isArm returns false for x86_64', () {
      final info = SystemInfo(
        osVersion: '14.0',
        architecture: 'x86_64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: 500,
      );

      expect(info.isArm, isFalse);
    });

    test('supports value equality', () {
      final info1 = SystemInfo(
        osVersion: '14.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: 500,
      );
      final info2 = SystemInfo(
        osVersion: '14.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: 500,
      );
      final info3 = SystemInfo(
        osVersion: '13.0',
        architecture: 'arm64',
        homeDirectory: '/Users/test',
        totalDiskSpace: 1000,
        freeDiskSpace: 500,
      );

      expect(info1, equals(info2));
      expect(info1, isNot(equals(info3)));
    });
  });
}
