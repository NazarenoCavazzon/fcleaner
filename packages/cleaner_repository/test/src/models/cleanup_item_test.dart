import 'package:cleaner_repository/src/models/models.dart';
import 'package:test/test.dart';

void main() {
  group('CleanupItem', () {
    test('can be instantiated', () {
      expect(
        CleanupItem(
          path: '/test/path',
          name: 'test',
          sizeBytes: 100,
          lastModified: DateTime(2024),
        ),
        isNotNull,
      );
    });

    test('supports value equality', () {
      final item1 = CleanupItem(
        path: '/test/path',
        name: 'test',
        sizeBytes: 100,
        lastModified: DateTime(2024),
      );
      final item2 = CleanupItem(
        path: '/test/path',
        name: 'test',
        sizeBytes: 100,
        lastModified: DateTime(2024),
      );
      final item3 = CleanupItem(
        path: '/other/path',
        name: 'test',
        sizeBytes: 100,
        lastModified: DateTime(2024),
      );

      expect(item1, equals(item2));
      expect(item1, isNot(equals(item3)));
    });

    group('copyWith', () {
      test('returns same object when no parameters provided', () {
        final item = CleanupItem(
          path: '/test/path',
          name: 'test',
          sizeBytes: 100,
          lastModified: DateTime(2024),
        );

        expect(item.copyWith(), equals(item));
      });

      test('replaces specified fields', () {
        final item = CleanupItem(
          path: '/test/path',
          name: 'test',
          sizeBytes: 100,
          lastModified: DateTime(2024),
        );

        final copy = item.copyWith(path: '/new/path', sizeBytes: 200);

        expect(copy.path, equals('/new/path'));
        expect(copy.sizeBytes, equals(200));
        expect(copy.name, equals('test'));
      });
    });
  });
}
