import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:path/path.dart' as p;

/// {@template file_info}
/// Information about a file or directory.
/// {@endtemplate}
class FileInfo extends Equatable {
  /// {@macro file_info}
  const FileInfo({
    required this.path,
    required this.size,
    required this.lastModified,
    required this.type,
  });

  /// The absolute path to the file/directory.
  final String path;

  /// Size in bytes.
  final int size;

  /// Last modification date.
  final DateTime lastModified;

  /// The type of file system entity.
  final FileSystemEntityType type;

  @override
  List<Object?> get props => [path, size, lastModified, type];
}

/// {@template process_result}
/// Result of executing a system process.
/// {@endtemplate}
class ProcessResultInfo extends Equatable {
  /// {@macro process_result}
  const ProcessResultInfo({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  /// The exit code of the process.
  final int exitCode;

  /// Standard output.
  final String stdout;

  /// Standard error.
  final String stderr;

  /// Whether the process completed successfully.
  bool get isSuccess => exitCode == 0;

  @override
  List<Object?> get props => [exitCode, stdout, stderr];
}

/// {@template macos_cleaner_exception}
/// Exception thrown by the macOS cleaner client.
/// {@endtemplate}
class MacOSCleanerException implements Exception {
  /// {@macro macos_cleaner_exception}
  const MacOSCleanerException(
    this.message, {
    this.originalError,
    this.stackTrace,
  });

  /// Error message.
  final String message;

  /// Original error if any.
  final Object? originalError;

  /// Stack trace if available.
  final StackTrace? stackTrace;

  @override
  String toString() => 'MacOSCleanerException: $message';
}

/// {@template file_system_client}
/// Client for file system operations.
///
/// This is a thin wrapper around Dart's File/Directory APIs
/// that provides a testable interface.
/// {@endtemplate}
class FileSystemClient {
  /// {@macro file_system_client}
  const FileSystemClient();

  /// Calculate the total size of a file or directory.
  ///
  /// Returns 0 if the path does not exist or cannot be accessed.
  int calculateSize(String path) {
    try {
      final type = _safeTypeOf(path);

      if (type == FileSystemEntityType.notFound) return 0;

      if (type == FileSystemEntityType.file) {
        return File(path).lengthSync();
      }

      if (type == FileSystemEntityType.directory) {
        var totalSize = 0;

        for (final entity in Directory(path).listSync(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is File) {
            try {
              totalSize += entity.lengthSync();
            } catch (_) {}
          }
        }

        return totalSize;
      }

      return 0;
    } catch (_) {
      return 0;
    }
  }

  /// Check if a path exists.
  bool exists(String path) =>
      _safeTypeOf(path) != FileSystemEntityType.notFound;

  /// Delete a file, directory, or link.
  ///
  /// Silently returns if the path does not exist.
  /// Throws [MacOSCleanerException] on failure.
  void delete(String path) {
    final type = _safeTypeOf(path);

    if (type == FileSystemEntityType.notFound) return;

    try {
      if (type == FileSystemEntityType.file) {
        File(path).deleteSync();
      } else if (type == FileSystemEntityType.directory) {
        Directory(path).deleteSync(recursive: true);
      } else if (type == FileSystemEntityType.link) {
        Link(path).deleteSync();
      }
    } catch (e, st) {
      throw MacOSCleanerException(
        'Failed to delete: $path',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  /// Find files matching a glob pattern.
  ///
  /// Supports simple glob patterns with * and ? wildcards.
  List<String> findFiles(String pattern) {
    try {
      final expandedPattern = expandPath(pattern);

      if (!_hasWildcards(expandedPattern)) {
        return exists(expandedPattern) ? [expandedPattern] : <String>[];
      }

      final directory = p.dirname(expandedPattern);
      final filePattern = p.basename(expandedPattern);

      final dir = Directory(directory);
      if (!dir.existsSync()) {
        return <String>[];
      }

      final matches = <String>[];
      for (final entity in dir.listSync(followLinks: false)) {
        final baseName = p.basename(entity.path);
        if (_matchesSimpleGlob(baseName, filePattern)) {
          matches.add(entity.path);
        }
      }

      return matches;
    } catch (_) {
      return <String>[];
    }
  }

  /// Get the last modified date of a file or directory.
  DateTime? getLastModified(String path) {
    try {
      final type = _safeTypeOf(path);

      if (type == FileSystemEntityType.file) {
        return File(path).lastModifiedSync();
      }

      if (type == FileSystemEntityType.directory) {
        return Directory(path).statSync().modified;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  /// List directory contents.
  Stream<FileSystemEntity> listDirectory(
    String path, {
    bool recursive = false,
    bool followLinks = false,
  }) {
    try {
      final dir = Directory(path);
      if (!dir.existsSync()) {
        return const Stream<FileSystemEntity>.empty();
      }

      return dir
          .list(recursive: recursive, followLinks: followLinks)
          .handleError((_) {});
    } catch (_) {
      return const Stream<FileSystemEntity>.empty();
    }
  }

  /// Get file name from a path.
  String getFileName(String path) => p.basename(path);

  /// Get directory name from a path.
  String getDirectoryName(String path) => p.dirname(path);

  /// Expand ~ to home directory.
  String expandPath(String path) {
    if (!path.startsWith('~')) return path;

    final home = Platform.environment['HOME'];

    if (home == null || home.isEmpty) {
      return path;
    }

    return path.replaceFirst('~', home);
  }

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

  FileSystemEntityType _safeTypeOf(String path) {
    try {
      return FileSystemEntity.typeSync(path);
    } catch (_) {
      return FileSystemEntityType.notFound;
    }
  }
}

/// {@template process_client}
/// Client for executing system processes.
///
/// Provides a testable wrapper around Process.run/runSync.
/// {@endtemplate}
class ProcessClient {
  /// {@macro process_client}
  const ProcessClient();

  /// Execute a command synchronously.
  ///
  /// Throws [MacOSCleanerException] on failure.
  ProcessResultInfo run(
    String command,
    List<String> args, {
    String? workingDirectory,
  }) {
    try {
      final result = Process.runSync(
        command,
        args,
        workingDirectory: workingDirectory,
      );

      return ProcessResultInfo(
        exitCode: result.exitCode,
        stdout: result.stdout.toString(),
        stderr: result.stderr.toString(),
      );
    } catch (e, st) {
      throw MacOSCleanerException(
        'Failed to run command: $command ${args.join(" ")}',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  /// Execute a command asynchronously.
  ///
  /// Throws [MacOSCleanerException] on failure.
  Future<ProcessResultInfo> runAsync(
    String command,
    List<String> args, {
    String? workingDirectory,
  }) async {
    try {
      final result = await Process.run(
        command,
        args,
        workingDirectory: workingDirectory,
      );

      return ProcessResultInfo(
        exitCode: result.exitCode,
        stdout: result.stdout.toString(),
        stderr: result.stderr.toString(),
      );
    } catch (e, st) {
      throw MacOSCleanerException(
        'Failed to run command: $command ${args.join(" ")}',
        originalError: e,
        stackTrace: st,
      );
    }
  }
}

/// {@template macos_cleaner_client}
/// Main client for macOS system cleaning operations.
///
/// Composes [FileSystemClient] and [ProcessClient] to provide
/// a unified interface for accessing macOS system data.
///
/// This is Layer 1 (Data) in the VGV architecture.
/// {@endtemplate}
class MacOSCleanerClient {
  /// {@macro macos_cleaner_client}
  const MacOSCleanerClient({
    FileSystemClient? fileSystemClient,
    ProcessClient? processClient,
  }) : _fileSystem = fileSystemClient ?? const FileSystemClient(),
       _process = processClient ?? const ProcessClient();

  final FileSystemClient _fileSystem;
  final ProcessClient _process;

  /// Get the file system client.
  FileSystemClient get fileSystem => _fileSystem;

  /// Get the process client.
  ProcessClient get process => _process;

  /// Get the user's home directory.
  String get homeDirectory =>
      Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'] ?? '';

  /// Get the operating system version.
  String getOSVersion() {
    try {
      final result = _process.run('sw_vers', ['-productVersion']);
      if (result.isSuccess) {
        return result.stdout.trim();
      }
      return 'Unknown';
    } catch (_) {
      return 'Unknown';
    }
  }

  /// Get the system architecture.
  String getArchitecture() {
    try {
      final result = _process.run('uname', ['-m']);
      if (result.isSuccess) {
        return result.stdout.trim();
      }
      return 'Unknown';
    } catch (_) {
      return 'Unknown';
    }
  }

  /// Find all installed applications.
  ///
  /// Returns a list of paths to .app bundles.
  List<String> findInstalledApps() {
    final appPaths = <String>[];
    final appLocations = [
      '/Applications',
      '$homeDirectory/Applications',
    ];

    for (final location in appLocations) {
      try {
        final dir = Directory(location);
        if (!dir.existsSync()) continue;

        for (final entity in dir.listSync(followLinks: false)) {
          if (entity.path.endsWith('.app')) {
            appPaths.add(entity.path);
          }
        }
      } catch (_) {}
    }

    return appPaths;
  }

  /// Read a plist file value using the `defaults` command.
  String? readPlistValue(String plistPath, String key) {
    try {
      final result = _process.run(
        'defaults',
        ['read', plistPath, key],
      );

      if (result.isSuccess) {
        return result.stdout.trim();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Read a plist file content directly.
  String? readPlistFile(String plistPath) {
    try {
      final file = File(plistPath);
      if (!file.existsSync()) return null;
      return file.readAsStringSync();
    } catch (_) {
      return null;
    }
  }

  /// Find bundle IDs using mdfind.
  List<String> findBundleIdsWithMdfind() {
    try {
      final result = _process.run(
        'mdfind',
        ["kMDItemKind == 'Application'"],
      );

      if (!result.isSuccess) return [];

      final bundleIds = <String>[];
      final lines = result.stdout.split('\n');

      for (final line in lines) {
        if (line.trim().isEmpty || !line.endsWith('.app')) continue;
        final plistPath = '${line.trim()}/Contents/Info.plist';
        final bundleId = readPlistValue(plistPath, 'CFBundleIdentifier');
        if (bundleId != null && bundleId.isNotEmpty) {
          bundleIds.add(bundleId);
        }
      }

      return bundleIds;
    } catch (_) {
      return [];
    }
  }

  /// Get running application bundle IDs using AppleScript.
  List<String> getRunningAppBundleIds() {
    try {
      final result = _process.run(
        'osascript',
        [
          '-e',
          'tell application "System Events" to get bundle identifier '
              'of every application process',
        ],
      );

      if (!result.isSuccess) return [];

      return result.stdout
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
