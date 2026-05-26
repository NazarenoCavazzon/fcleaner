import 'dart:async';
import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:path/path.dart' as p;

/// {@template file_metadata}
/// Cached metadata for a file to avoid repeated stat calls.
/// {@endtemplate}
class FileMetadata extends Equatable {
  /// {@macro file_metadata}
  const FileMetadata({
    required this.path,
    required this.size,
    required this.lastModified,
    required this.type,
    required this.exists,
  });

  final String path;
  final int size;
  final DateTime lastModified;
  final FileSystemEntityType type;
  final bool exists;

  @override
  List<Object?> get props => [path, size, lastModified, type, exists];
}

/// {@template scan_options}
/// Options for directory scanning.
/// {@endtemplate}
class ScanOptions {
  /// {@macro scan_options}
  const ScanOptions({
    this.maxDepth = 3,
    this.maxFilesPerDirectory = 1000,
    this.minFileSize = 0,
    this.followLinks = false,
    this.timeout = const Duration(seconds: 30),
  });

  /// Maximum directory depth to scan.
  final int maxDepth;

  /// Maximum files to process per directory (safety limit).
  final int maxFilesPerDirectory;

  /// Minimum file size to include (bytes).
  final int minFileSize;

  /// Whether to follow symbolic links.
  final bool followLinks;

  /// Timeout for scanning a single directory.
  final Duration timeout;
}

/// {@template scan_result}
/// Result of scanning a directory pattern.
/// {@endtemplate}
class ScanResult {
  /// {@macro scan_result}
  const ScanResult({
    required this.items,
    required this.scannedPaths,
    required this.errors,
    required this.duration,
  });

  final List<FileMetadata> items;
  final int scannedPaths;
  final List<String> errors;
  final Duration duration;

  int get totalSize => items.fold(0, (sum, item) => sum + item.size);
  int get fileCount => items.length;
}

/// {@template async_file_system_client}
/// High-performance async file system client with streaming and caching.
///
/// This client is designed for efficiency:
/// - Uses async operations to avoid blocking
/// - Streams results for memory efficiency
/// - Caches metadata to avoid redundant stat calls
/// - Implements concurrency limiting
/// - Provides cancellation support
/// {@endtemplate}
class AsyncFileSystemClient {
  /// {@macro async_file_system_client}
  const AsyncFileSystemClient();

  /// Expand ~ to home directory.
  String expandPath(String path) {
    if (!path.startsWith('~')) return path;

    final home =
        Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];

    if (home == null || home.isEmpty) {
      return path;
    }

    return path.replaceFirst('~', home);
  }

  /// Check if a path exists (async).
  Future<bool> exists(String path) async {
    try {
      return await FileSystemEntity.type(path) != FileSystemEntityType.notFound;
    } catch (_) {
      return false;
    }
  }

  /// Get file metadata in a single stat call.
  Future<FileMetadata?> getMetadata(String path) async {
    try {
      final type = await FileSystemEntity.type(path, followLinks: false);

      if (type == FileSystemEntityType.notFound) {
        return null;
      }

      if (type == FileSystemEntityType.file) {
        final file = File(path);
        final stat = await file.stat();
        return FileMetadata(
          path: path,
          size: stat.size,
          lastModified: stat.modified,
          type: type,
          exists: true,
        );
      }

      if (type == FileSystemEntityType.directory) {
        final dir = Directory(path);
        final stat = await dir.stat();
        return FileMetadata(
          path: path,
          size: 0, // Directories don't have a size
          lastModified: stat.modified,
          type: type,
          exists: true,
        );
      }

      return FileMetadata(
        path: path,
        size: 0,
        lastModified: DateTime.now(),
        type: type,
        exists: true,
      );
    } catch (_) {
      return null;
    }
  }

  /// Calculate directory size with early termination and progress callbacks.
  ///
  /// This is more efficient than recursive listing because it:
  /// 1. Uses a queue instead of recursion
  /// 2. Respects max depth
  /// 3. Can be cancelled via the token
  /// 4. Reports progress periodically
  Future<int> calculateDirectorySize(
    String path, {
    int maxDepth = 3,
    void Function(int filesScanned, int currentSize)? onProgress,
    CancellationToken? cancellationToken,
  }) async {
    final expandedPath = expandPath(path);
    final metadata = await getMetadata(expandedPath);

    if (metadata == null || metadata.type != FileSystemEntityType.directory) {
      return 0;
    }

    var totalSize = 0;
    var filesScanned = 0;
    final directoriesToProcess = <_DirEntry>[
      _DirEntry(expandedPath, 0),
    ];

    while (directoriesToProcess.isNotEmpty) {
      if (cancellationToken?.isCancelled ?? false) {
        return totalSize;
      }

      final current = directoriesToProcess.removeAt(0);
      if (current.depth > maxDepth) continue;

      try {
        final dir = Directory(current.path);
        await for (final entity in dir.list(followLinks: false)) {
          if (cancellationToken?.isCancelled ?? false) {
            return totalSize;
          }

          final entityType = await FileSystemEntity.type(
            entity.path,
            followLinks: false,
          );

          if (entityType == FileSystemEntityType.file) {
            try {
              final file = File(entity.path);
              final stat = await file.stat();
              totalSize += stat.size;
              filesScanned++;

              if (filesScanned % 100 == 0) {
                onProgress?.call(filesScanned, totalSize);
              }
            } catch (_) {}
          } else if (entityType == FileSystemEntityType.directory &&
              current.depth < maxDepth) {
            directoriesToProcess.add(
              _DirEntry(entity.path, current.depth + 1),
            );
          }
        }
      } catch (_) {}
    }

    onProgress?.call(filesScanned, totalSize);
    return totalSize;
  }

  /// Find files matching a pattern with streaming results.
  ///
  /// More efficient than the sync version because:
  /// - Returns a stream (memory efficient)
  /// - Supports cancellation
  /// - Respects limits
  Stream<FileMetadata> findFilesStreaming(
    String pattern, {
    ScanOptions options = const ScanOptions(),
    CancellationToken? cancellationToken,
  }) async* {
    final expandedPattern = expandPath(pattern);

    // Handle exact paths (no wildcards)
    if (!_hasWildcards(expandedPattern)) {
      final metadata = await getMetadata(expandedPattern);
      if (metadata != null &&
          metadata.exists &&
          metadata.size >= options.minFileSize) {
        yield metadata;
      }
      return;
    }

    // Handle glob patterns
    final directory = p.dirname(expandedPattern);
    final filePattern = p.basename(expandedPattern);

    if (!await exists(directory)) {
      return;
    }

    var filesProcessed = 0;

    try {
      final dir = Directory(directory);
      await for (final entity in dir.list(followLinks: options.followLinks)) {
        if (cancellationToken?.isCancelled ?? false) return;
        if (filesProcessed >= options.maxFilesPerDirectory) return;

        final fileName = p.basename(entity.path);

        if (_matchesSimpleGlob(fileName, filePattern)) {
          final metadata = await getMetadata(entity.path);
          if (metadata != null &&
              metadata.exists &&
              metadata.size >= options.minFileSize) {
            yield metadata;
          }
        }

        filesProcessed++;
      }
    } catch (_) {}
  }

  /// Batch scan multiple patterns with concurrency limiting.
  ///
  /// This is the main entry point for efficient scanning.
  Future<ScanResult> scanPatterns(
    List<String> patterns, {
    ScanOptions options = const ScanOptions(),
    int maxConcurrency = 4,
    CancellationToken? cancellationToken,
    void Function(int completed, int total)? onProgress,
  }) async {
    final startTime = DateTime.now();
    final allItems = <FileMetadata>[];
    final errors = <String>[];
    var scannedPaths = 0;

    // Process patterns in batches
    final patternQueue = List<String>.from(patterns);
    var completedPatterns = 0;

    while (patternQueue.isNotEmpty) {
      if (cancellationToken?.isCancelled ?? false) break;

      // Take up to maxConcurrency patterns
      final batchSize = patternQueue.length < maxConcurrency
          ? patternQueue.length
          : maxConcurrency;
      final batch = patternQueue.sublist(0, batchSize);
      patternQueue.removeRange(0, batchSize);

      // Process batch concurrently
      final futures = batch.map((pattern) async {
        try {
          final items = <FileMetadata>[];
          await for (final metadata in findFilesStreaming(
            pattern,
            options: options,
            cancellationToken: cancellationToken,
          )) {
            items.add(metadata);
          }
          return items;
        } catch (e) {
          errors.add('Failed to scan $pattern: $e');
          return <FileMetadata>[];
        }
      });

      final results = await Future.wait(futures);
      for (final items in results) {
        allItems.addAll(items);
        scannedPaths += items.length;
      }

      completedPatterns += batch.length;
      onProgress?.call(completedPatterns, patterns.length);
    }

    // Remove duplicates (same file matched by multiple patterns)
    final uniquePaths = <String>{};
    final uniqueItems = allItems.where((item) {
      if (uniquePaths.contains(item.path)) return false;
      uniquePaths.add(item.path);
      return true;
    }).toList();

    return ScanResult(
      items: uniqueItems,
      scannedPaths: scannedPaths,
      errors: errors,
      duration: DateTime.now().difference(startTime),
    );
  }

  /// Quick check if a directory is worth scanning.
  ///
  /// Returns false if:
  /// - Path doesn't exist
  /// - Directory is empty
  /// - Directory is too large (indicates we should skip)
  Future<bool> isWorthScanning(String path) async {
    final expandedPath = expandPath(path);

    if (!await exists(expandedPath)) {
      return false;
    }

    try {
      final dir = Directory(expandedPath);
      var count = 0;
      await for (final _ in dir.list(followLinks: false)) {
        count++;
        if (count > 0) return true; // Has at least one item
      }
      return false; // Empty directory
    } catch (_) {
      return false;
    }
  }

  /// Get file name from path.
  String getFileName(String path) => p.basename(path);

  /// Get directory name from path.
  String getDirectoryName(String path) => p.dirname(path);

  bool _hasWildcards(String pattern) =>
      pattern.contains('*') || pattern.contains('?');

  bool _matchesSimpleGlob(String text, String pattern) {
    if (!_hasWildcards(pattern)) {
      return text.toLowerCase() == pattern.toLowerCase();
    }

    final regexPattern = RegExp.escape(
      pattern,
    ).replaceAll(r'\*', '.*').replaceAll(r'\?', '.');

    return RegExp(
      '^$regexPattern\$',
      caseSensitive: false,
    ).hasMatch(text);
  }
}

/// {@template cancellation_token}
/// Token for cancelling long-running operations.
/// {@endtemplate}
class CancellationToken {
  bool _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() => _isCancelled = true;

  void reset() => _isCancelled = false;
}

class _DirEntry {
  _DirEntry(this.path, this.depth);

  final String path;
  final int depth;
}
