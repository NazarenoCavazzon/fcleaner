// ignore_for_file: prefer_const_constructors
import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('AppInfo', () {
    test('can be instantiated', () {
      expect(
        AppInfo(
          name: 'Test App',
          bundleId: 'com.test.app',
          appPath: '/Applications/Test.app',
          totalSize: 1000000,
          relatedPaths: const ['/path/1', '/path/2'],
          installDate: DateTime(2024),
        ),
        isNotNull,
      );
    });

    test('displaySize returns formatted size', () {
      final app = AppInfo(
        name: 'Test App',
        bundleId: 'com.test.app',
        appPath: '/Applications/Test.app',
        totalSize: 1024 * 1024 * 100, // 100 MB
        relatedPaths: const [],
      );

      expect(app.displaySize, equals('100.00 MB'));
    });

    test('relatedFilesCount returns correct count', () {
      final app = AppInfo(
        name: 'Test App',
        bundleId: 'com.test.app',
        appPath: '/Applications/Test.app',
        totalSize: 1000000,
        relatedPaths: const ['/path/1', '/path/2', '/path/3'],
      );

      expect(app.relatedFilesCount, equals(3));
    });

    test('hasRelatedFiles returns true when paths exist', () {
      final app = AppInfo(
        name: 'Test App',
        bundleId: 'com.test.app',
        appPath: '/Applications/Test.app',
        totalSize: 1000000,
        relatedPaths: const ['/path/1'],
      );

      expect(app.hasRelatedFiles, isTrue);
    });

    test('hasRelatedFiles returns false when no paths', () {
      final app = AppInfo(
        name: 'Test App',
        bundleId: 'com.test.app',
        appPath: '/Applications/Test.app',
        totalSize: 1000000,
        relatedPaths: const [],
      );

      expect(app.hasRelatedFiles, isFalse);
    });

    test('supports value equality', () {
      final app1 = AppInfo(
        name: 'Test App',
        bundleId: 'com.test.app',
        appPath: '/Applications/Test.app',
        totalSize: 1000000,
        relatedPaths: const ['/path/1'],
      );
      final app2 = AppInfo(
        name: 'Test App',
        bundleId: 'com.test.app',
        appPath: '/Applications/Test.app',
        totalSize: 1000000,
        relatedPaths: const ['/path/1'],
      );
      final app3 = AppInfo(
        name: 'Other App',
        bundleId: 'com.test.app',
        appPath: '/Applications/Test.app',
        totalSize: 1000000,
        relatedPaths: const ['/path/1'],
      );

      expect(app1, equals(app2));
      expect(app1, isNot(equals(app3)));
    });
  });
}
