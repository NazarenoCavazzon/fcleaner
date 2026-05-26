import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('AnalysisResult', () {
    final testCategories = [
      CleanupCategory(
        id: 'cat1',
        name: 'Category 1',
        description: 'Test',
        items: [
          CleanupItem(
            path: '/test/1',
            name: 'item1',
            sizeBytes: 100,
            lastModified: DateTime(2024),
          ),
        ],
      ),
      CleanupCategory(
        id: 'cat2',
        name: 'Category 2',
        description: 'Test',
        items: [
          CleanupItem(
            path: '/test/2',
            name: 'item2',
            sizeBytes: 200,
            lastModified: DateTime(2024),
          ),
          CleanupItem(
            path: '/test/3',
            name: 'item3',
            sizeBytes: 300,
            lastModified: DateTime(2024),
          ),
        ],
      ),
    ];

    const testSystemInfo = SystemInfo(
      osVersion: '14.0',
      architecture: 'arm64',
      homeDirectory: '/Users/test',
      totalDiskSpace: 1000000,
      freeDiskSpace: 500000,
    );

    test('can be instantiated', () {
      expect(
        AnalysisResult(
          categories: testCategories,
          analyzedAt: DateTime(2024),
          systemInfo: testSystemInfo,
          installedApps: const [],
        ),
        isNotNull,
      );
    });

    test('calculates totalSize correctly', () {
      final result = AnalysisResult(
        categories: testCategories,
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );

      expect(result.totalSize, equals(600));
    });

    test('calculates totalItems correctly', () {
      final result = AnalysisResult(
        categories: testCategories,
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );

      expect(result.totalItems, equals(3));
    });

    test('hasCleanableItems returns true when items exist', () {
      final result = AnalysisResult(
        categories: testCategories,
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );

      expect(result.hasCleanableItems, isTrue);
    });

    test('hasCleanableItems returns false when no items', () {
      final result = AnalysisResult(
        categories: const [],
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );

      expect(result.hasCleanableItems, isFalse);
    });

    test('nonEmptyCategories filters empty categories', () {
      final result = AnalysisResult(
        categories: [
          ...testCategories,
          const CleanupCategory(
            id: 'empty',
            name: 'Empty',
            description: 'Test',
            items: [],
          ),
        ],
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );

      expect(result.nonEmptyCategories.length, equals(2));
    });

    group('getItemsToDelete', () {
      test('returns items for specified categories', () {
        final result = AnalysisResult(
          categories: testCategories,
          analyzedAt: DateTime(2024),
          systemInfo: testSystemInfo,
          installedApps: const [],
        );

        final items = result.getItemsToDelete(['cat1']);

        expect(items.length, equals(1));
        expect(items.first.name, equals('item1'));
      });

      test('excludes whitelisted items', () {
        final result = AnalysisResult(
          categories: [
            CleanupCategory(
              id: 'cat1',
              name: 'Category 1',
              description: 'Test',
              items: [
                CleanupItem(
                  path: '/test/1',
                  name: 'item1',
                  sizeBytes: 100,
                  lastModified: DateTime(2024),
                  isWhitelisted: true,
                ),
                CleanupItem(
                  path: '/test/2',
                  name: 'item2',
                  sizeBytes: 200,
                  lastModified: DateTime(2024),
                ),
              ],
            ),
          ],
          analyzedAt: DateTime(2024),
          systemInfo: testSystemInfo,
          installedApps: const [],
        );

        final items = result.getItemsToDelete(['cat1']);

        expect(items.length, equals(1));
        expect(items.first.name, equals('item2'));
      });
    });

    group('getPreview', () {
      test('returns preview for specified categories', () {
        final result = AnalysisResult(
          categories: testCategories,
          analyzedAt: DateTime(2024),
          systemInfo: testSystemInfo,
          installedApps: const [],
        );

        final preview = result.getPreview(['cat1']);

        expect(preview.totalItems, equals(1));
        expect(preview.totalBytes, equals(100));
        expect(preview.categoryIds, equals(['cat1']));
      });
    });

    test('supports value equality', () {
      final result1 = AnalysisResult(
        categories: testCategories,
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );
      final result2 = AnalysisResult(
        categories: testCategories,
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );
      final result3 = AnalysisResult(
        categories: const [],
        analyzedAt: DateTime(2024),
        systemInfo: testSystemInfo,
        installedApps: const [],
      );

      expect(result1, equals(result2));
      expect(result1, isNot(equals(result3)));
    });
  });
}
