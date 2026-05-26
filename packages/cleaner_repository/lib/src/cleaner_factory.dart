import 'dart:io';

import 'package:cleaner_repository/src/analysis/analysis.dart';
import 'package:cleaner_repository/src/cleaner_repository.dart';
import 'package:cleaner_repository/src/macos/macos.dart';

/// {@template cleaner_factory}
/// Factory for creating platform-specific [CleanerRepository] instances.
/// 
/// Usage:
/// ```dart
/// final cleaner = CleanerFactory.create();
/// ```
/// 
/// With disk space provider:
/// ```dart
/// final cleaner = CleanerFactory.create(
///   diskSpaceProvider: () async {
///     final total = await DiskUsage.totalSpace();
///     final free = await DiskUsage.freeSpace();
///     return DiskSpaceInfo(totalBytes: total ?? 0, freeBytes: free ?? 0);
///   },
/// );
/// ```
/// {@endtemplate}
class CleanerFactory {
  /// {@macro cleaner_factory}
  const CleanerFactory._();

  /// Create a [CleanerRepository] appropriate for the current platform.
  /// 
  /// [diskSpaceProvider] is optional and allows injecting disk space retrieval
  /// logic from the main app (which has access to Flutter plugins).
  /// 
  /// Throws [UnsupportedError] if the platform is not supported.
  static CleanerRepository create({
    DiskSpaceProvider? diskSpaceProvider,
  }) {
    if (Platform.isMacOS) {
      return MacOSCleaner(diskSpaceProvider: diskSpaceProvider);
    }

    throw UnsupportedError(
      'Platform not supported: ${Platform.operatingSystem}',
    );
  }
}
