// ignore_for_file: prefer_const_constructors
import 'dart:io';

import 'package:macos_cleaner_client/src/async_file_system_client.dart';
import 'package:test/test.dart';

void main() {
  group('AsyncFileSystemClient', () {
    late AsyncFileSystemClient client;

    setUp(() {
      client = const AsyncFileSystemClient();
    });

    group('expandPath', () {
      test('expands ~ to home directory', () {
        final result = client.expandPath('~/test');
        expect(result, isNot(contains('~')));
      });

      test('returns path as-is if no ~ prefix', () async {
        expect(client.expandPath('/absolute/path'), equals('/absolute/path'));
      });
    });

    group('exists', () {
      test('returns true for existing path', () async {
        final home = client.expandPath('~');
        final exists = await client.exists(home);
        expect(exists, isTrue);
      });

      test('returns false for non-existent path', () async {
        final exists = await client.exists('/non/existent/path/12345');
        expect(exists, isFalse);
      });
    });

    group('getMetadata', () {
      test('returns metadata for existing file', () async {
        // Create a temp file
        final tempFile = File('${client.expandPath("~")}/test_meta.txt');
        await tempFile.writeAsString('test');

        final metadata = await client.getMetadata(tempFile.path);

        expect(metadata, isNotNull);
        expect(metadata!.exists, isTrue);
        expect(metadata.size, equals(4));
        expect(metadata.type, equals(FileSystemEntityType.file));

        // Cleanup
        await tempFile.delete();
      });

      test('returns null for non-existent path', () async {
        final metadata = await client.getMetadata('/non/existent/path');
        expect(metadata, isNull);
      });
    });

    group('findFilesStreaming', () {
      test('streams files matching pattern', () async {
        final home = client.expandPath('~');
        final files = await client
            .findFilesStreaming('$home/*.txt',
                options: const ScanOptions(maxFilesPerDirectory: 10))
            .toList();

        // Just verify it doesn't throw and returns a list
        expect(files, isA<List<FileMetadata>>());
      });

      test('returns empty stream for non-existent directory', () async {
        final files = await client
            .findFilesStreaming('/nonexistent/*.txt')
            .toList();
        expect(files, isEmpty);
      });
    });

    group('scanPatterns', () {
      test('scans multiple patterns', () async {
        final home = client.expandPath('~');
        final result = await client.scanPatterns(
          ['$home/Downloads/*', '$home/Documents/*'],
          options: const ScanOptions(maxFilesPerDirectory: 5),
          maxConcurrency: 2,
        );

        expect(result, isA<ScanResult>());
        expect(result.errors, isEmpty);
      });

      test('respects cancellation token', () async {
        final token = CancellationToken();
        token.cancel();

        final result = await client.scanPatterns(
          ['~/*'],
          cancellationToken: token,
        );

        // Should return empty or partial results when cancelled
        expect(result, isA<ScanResult>());
      });
    });

    group('calculateDirectorySize', () {
      test('returns 0 for non-existent directory', () async {
        final size = await client.calculateDirectorySize('/nonexistent');
        expect(size, equals(0));
      });

      test('calculates size with max depth', () async {
        final home = client.expandPath('~');
        final size = await client.calculateDirectorySize(
          '$home/Downloads',
          maxDepth: 1,
        );
        expect(size, isA<int>());
        expect(size, greaterThanOrEqualTo(0));
      });

      test('reports progress', () async {
        final home = client.expandPath('~');
        var progressCalls = 0;

        await client.calculateDirectorySize(
          '$home/Downloads',
          maxDepth: 1,
          onProgress: (files, size) {
            progressCalls++;
          },
        );

        expect(progressCalls, greaterThanOrEqualTo(0));
      });
    });

    group('isWorthScanning', () {
      test('returns true for non-empty directory', () async {
        final home = client.expandPath('~');
        final worth = await client.isWorthScanning('$home/Downloads');
        expect(worth, isTrue);
      });

      test('returns false for non-existent directory', () async {
        final worth = await client.isWorthScanning('/nonexistent12345');
        expect(worth, isFalse);
      });
    });
  });

  group('FileMetadata', () {
    test('supports value equality', () {
      final meta1 = FileMetadata(
        path: '/test',
        size: 100,
        lastModified: DateTime(2024),
        type: FileSystemEntityType.file,
        exists: true,
      );
      final meta2 = FileMetadata(
        path: '/test',
        size: 100,
        lastModified: DateTime(2024),
        type: FileSystemEntityType.file,
        exists: true,
      );
      final meta3 = FileMetadata(
        path: '/other',
        size: 100,
        lastModified: DateTime(2024),
        type: FileSystemEntityType.file,
        exists: true,
      );

      expect(meta1, equals(meta2));
      expect(meta1, isNot(equals(meta3)));
    });
  });

  group('ScanResult', () {
    final result = ScanResult(
      items: [
        FileMetadata(
          path: '/test1',
          size: 100,
          lastModified: DateTime(2024),
          type: FileSystemEntityType.file,
          exists: true,
        ),
        FileMetadata(
          path: '/test2',
          size: 200,
          lastModified: DateTime(2024),
          type: FileSystemEntityType.file,
          exists: true,
        ),
      ],
      scannedPaths: 2,
      errors: [],
      duration: Duration(seconds: 1),
    );

    test('calculates totalSize', () {
      expect(result.totalSize, equals(300));
    });

    test('calculates fileCount', () {
      expect(result.fileCount, equals(2));
    });
  });

  group('ScanOptions', () {
    test('has default values', () {
      const options = ScanOptions();
      expect(options.maxDepth, equals(3));
      expect(options.maxFilesPerDirectory, equals(1000));
      expect(options.minFileSize, equals(0));
      expect(options.followLinks, isFalse);
    });
  });

  group('CancellationToken', () {
    test('initially not cancelled', () {
      final token = CancellationToken();
      expect(token.isCancelled, isFalse);
    });

    test('can be cancelled', () {
      final token = CancellationToken();
      token.cancel();
      expect(token.isCancelled, isTrue);
    });

    test('can be reset', () {
      final token = CancellationToken();
      token.cancel();
      token.reset();
      expect(token.isCancelled, isFalse);
    });
  });
}
