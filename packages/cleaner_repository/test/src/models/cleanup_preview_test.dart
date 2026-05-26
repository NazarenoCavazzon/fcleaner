// ignore_for_file: prefer_const_constructors
import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('CleanupPreview', () {
    final testItems = [
      CleanupItem(
        path: '/test/1',
        name: 'item1',
        sizeBytes: 100,
        lastModified: DateTime(2024),
      ),
      CleanupItem(
        path: '/test/2',
        name: 'item2',
        sizeBytes: 200,
        lastModified: DateTime(2024),
      ),
    ];

    final testItemsByCategory = {
      'cat1': CategoryPreview(
        categoryId: 'cat1',
        categoryName: 'Category 1',
        items: testItems,
      ),
    };

    test('can be instantiated', () {
      expect(
        CleanupPreview(
          categoryIds: const ['cat1'],
          totalItems: 2,
          totalBytes: 300,
          itemsByCategory: testItemsByCategory,
        ),
        isNotNull,
      );
    });

    test('hasItems returns true when items exist', () {
      final preview = CleanupPreview(
        categoryIds: const ['cat1'],
        totalItems: 2,
        totalBytes: 300,
        itemsByCategory: testItemsByCategory,
      );

      expect(preview.hasItems, isTrue);
    });

    test('hasItems returns false when no items', () {
      final preview = CleanupPreview(
        categoryIds: const [],
        totalItems: 0,
        totalBytes: 0,
        itemsByCategory: const {},
      );

      expect(preview.hasItems, isFalse);
    });

    test('isEmpty returns true when no items', () {
      final preview = CleanupPreview(
        categoryIds: const [],
        totalItems: 0,
        totalBytes: 0,
        itemsByCategory: const {},
      );

      expect(preview.isEmpty, isTrue);
    });

    test('categoriesBySize returns categories sorted by size', () {
      final preview = CleanupPreview(
        categoryIds: const ['cat1', 'cat2'],
        totalItems: 3,
        totalBytes: 600,
        itemsByCategory: {
          'cat1': CategoryPreview(
            categoryId: 'cat1',
            categoryName: 'Small',
            items: [
              CleanupItem(
                path: '/test/1',
                name: 'item1',
                sizeBytes: 100,
                lastModified: DateTime(2024),
              ),
            ],
          ),
          'cat2': CategoryPreview(
            categoryId: 'cat2',
            categoryName: 'Large',
            items: [
              CleanupItem(
                path: '/test/2',
                name: 'item2',
                sizeBytes: 500,
                lastModified: DateTime(2024),
              ),
            ],
          ),
        },
      );

      final sorted = preview.categoriesBySize;
      expect(sorted.first.categoryName, equals('Large'));
      expect(sorted.last.categoryName, equals('Small'));
    });

    test('supports value equality', () {
      final preview1 = CleanupPreview(
        categoryIds: const ['cat1'],
        totalItems: 2,
        totalBytes: 300,
        itemsByCategory: testItemsByCategory,
      );
      final preview2 = CleanupPreview(
        categoryIds: const ['cat1'],
        totalItems: 2,
        totalBytes: 300,
        itemsByCategory: testItemsByCategory,
      );
      final preview3 = CleanupPreview(
        categoryIds: const ['cat2'],
        totalItems: 2,
        totalBytes: 300,
        itemsByCategory: testItemsByCategory,
      );

      expect(preview1, equals(preview2));
      expect(preview1, isNot(equals(preview3)));
    });
  });

  group('CategoryPreview', () {
    final testItems = [
      CleanupItem(
        path: '/test/1',
        name: 'item1',
        sizeBytes: 100,
        lastModified: DateTime(2024),
      ),
      CleanupItem(
        path: '/test/2',
        name: 'item2',
        sizeBytes: 200,
        lastModified: DateTime(2024),
      ),
      CleanupItem(
        path: '/test/3',
        name: 'item3',
        sizeBytes: 50,
        lastModified: DateTime(2024),
      ),
    ];

    test('can be instantiated', () {
      expect(
        CategoryPreview(
          categoryId: 'cat1',
          categoryName: 'Category 1',
          items: testItems,
        ),
        isNotNull,
      );
    });

    test('calculates totalBytes correctly', () {
      final preview = CategoryPreview(
        categoryId: 'cat1',
        categoryName: 'Category 1',
        items: testItems,
      );

      expect(preview.totalBytes, equals(350));
    });

    test('calculates itemCount correctly', () {
      final preview = CategoryPreview(
        categoryId: 'cat1',
        categoryName: 'Category 1',
        items: testItems,
      );

      expect(preview.itemCount, equals(3));
    });

    test('largestItems returns items sorted by size', () {
      final preview = CategoryPreview(
        categoryId: 'cat1',
        categoryName: 'Category 1',
        items: testItems,
      );

      final sorted = preview.largestItems;
      expect(sorted.first.sizeBytes, equals(200));
      expect(sorted.last.sizeBytes, equals(50));
    });

    test('topItems returns specified limit', () {
      final preview = CategoryPreview(
        categoryId: 'cat1',
        categoryName: 'Category 1',
        items: testItems,
      );

      final top2 = preview.topItems(2);
      expect(top2.length, equals(2));
      expect(top2.first.sizeBytes, equals(200));
    });

    test('supports value equality', () {
      final preview1 = CategoryPreview(
        categoryId: 'cat1',
        categoryName: 'Category 1',
        items: testItems,
      );
      final preview2 = CategoryPreview(
        categoryId: 'cat1',
        categoryName: 'Category 1',
        items: testItems,
      );
      final preview3 = CategoryPreview(
        categoryId: 'cat2',
        categoryName: 'Category 1',
        items: testItems,
      );

      expect(preview1, equals(preview2));
      expect(preview1, isNot(equals(preview3)));
    });
  });
}
