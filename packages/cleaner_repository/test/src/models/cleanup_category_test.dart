import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('CleanupCategory', () {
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

    test('can be instantiated', () {
      expect(
        CleanupCategory(
          id: 'test',
          name: 'Test',
          description: 'Test description',
          items: testItems,
        ),
        isNotNull,
      );
    });

    test('calculates totalSize correctly', () {
      final category = CleanupCategory(
        id: 'test',
        name: 'Test',
        description: 'Test description',
        items: testItems,
      );

      expect(category.totalSize, equals(300));
    });

    test('calculates itemCount correctly', () {
      final category = CleanupCategory(
        id: 'test',
        name: 'Test',
        description: 'Test description',
        items: testItems,
      );

      expect(category.itemCount, equals(2));
    });

    test('isEmpty returns true for empty items', () {
      const category = CleanupCategory(
        id: 'test',
        name: 'Test',
        description: 'Test description',
        items: [],
      );

      expect(category.isEmpty, isTrue);
      expect(category.isNotEmpty, isFalse);
    });

    test('isNotEmpty returns true for non-empty items', () {
      final category = CleanupCategory(
        id: 'test',
        name: 'Test',
        description: 'Test description',
        items: testItems,
      );

      expect(category.isNotEmpty, isTrue);
      expect(category.isEmpty, isFalse);
    });

    test('supports value equality', () {
      final cat1 = CleanupCategory(
        id: 'test',
        name: 'Test',
        description: 'Test description',
        items: testItems,
      );
      final cat2 = CleanupCategory(
        id: 'test',
        name: 'Test',
        description: 'Test description',
        items: testItems,
      );
      final cat3 = CleanupCategory(
        id: 'other',
        name: 'Test',
        description: 'Test description',
        items: testItems,
      );

      expect(cat1, equals(cat2));
      expect(cat1, isNot(equals(cat3)));
    });
  });
}
