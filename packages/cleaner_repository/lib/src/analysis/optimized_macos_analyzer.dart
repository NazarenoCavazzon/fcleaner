import 'dart:async';

import 'package:cleaner_repository/src/analysis/analysis_progress.dart';
import 'package:cleaner_repository/src/analysis/disk_space_provider.dart';
import 'package:cleaner_repository/src/cleaner_repository.dart';
import 'package:cleaner_repository/src/macos/macos_constants.dart';
import 'package:cleaner_repository/src/models/models.dart';
import 'package:macos_cleaner_client/macos_cleaner_client.dart';

/// {@template optimized_macos_analyzer}
/// High-performance analyzer for macOS with progress reporting.
///
/// Performance optimizations:
/// - Async operations (non-blocking)
/// - Concurrent scanning with limits
/// - Streaming results (memory efficient)
/// - Early termination for empty directories
/// - Smart batching of file operations
/// - Cancellation support
/// {@endtemplate}
class OptimizedMacOSAnalyzer {
  /// {@macro optimized_macos_analyzer}
  OptimizedMacOSAnalyzer({
    MacOSCleanerClient? client,
    AsyncFileSystemClient? asyncClient,
    this.maxConcurrentCategories = 3,
    this.maxConcurrentPatterns = 4,
    DiskSpaceProvider? diskSpaceProvider,
  })  : _client = client ?? const MacOSCleanerClient(),
        _asyncClient = asyncClient ?? const AsyncFileSystemClient(),
        _diskSpaceProvider = diskSpaceProvider ?? defaultDiskSpaceProvider;

  final MacOSCleanerClient _client;
  final AsyncFileSystemClient _asyncClient;
  final DiskSpaceProvider _diskSpaceProvider;

  /// Maximum categories to scan concurrently.
  final int maxConcurrentCategories;

  /// Maximum patterns per category to scan concurrently.
  final int maxConcurrentPatterns;

  final _progressController = StreamController<AnalysisProgress>.broadcast();
  final _cancellationToken = CancellationToken();

  /// Progress stream for monitoring analysis.
  Stream<AnalysisProgress> get progress => _progressController.stream;

  /// Cancel the current analysis.
  void cancel() => _cancellationToken.cancel();

  /// Perform a full system analysis with progress reporting.
  Future<AnalysisResult> analyze() async {
    final startTime = DateTime.now();
    _cancellationToken.reset();

    _emitProgress(
      AnalysisProgress(
        phase: AnalysisPhase.initializing,
        completedCategories: 0,
        totalCategories: 0,
        scannedItems: 0,
        currentCategory: null,
        elapsed: Duration.zero,
      ),
    );

    try {
      // Phase 1: System info (fast)
      _emitProgress(
        AnalysisProgress(
          phase: AnalysisPhase.scanningSystem,
          completedCategories: 0,
          totalCategories: 0,
          scannedItems: 0,
          currentCategory: null,
          elapsed: DateTime.now().difference(startTime),
        ),
      );

      final systemInfo = await _getSystemInfo();

      // Phase 2: Categories (parallel with app scanning)
      _emitProgress(
        AnalysisProgress(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: 0,
          totalCategories: _getCategoryDefinitions(systemInfo).length,
          scannedItems: 0,
          currentCategory: null,
          elapsed: DateTime.now().difference(startTime),
        ),
      );

      // Run category scanning and app scanning in parallel
      final results = await Future.wait([
        _scanCategories(systemInfo, startTime),
        _scanInstalledApps(),
      ]);

      final categories = results[0] as List<CleanupCategory>;
      final installedApps = results[1] as List<AppInfo>;

      // Phase 3: Processing
      _emitProgress(
        AnalysisProgress(
          phase: AnalysisPhase.processing,
          completedCategories: categories.length,
          totalCategories: categories.length,
          scannedItems: categories.fold(0, (sum, c) => sum + c.itemCount),
          currentCategory: null,
          elapsed: DateTime.now().difference(startTime),
        ),
      );

      // Filter out empty categories and sort by size
      final nonEmptyCategories = categories
          .where((c) => c.isNotEmpty)
          .toList()
        ..sort((a, b) => b.totalSize.compareTo(a.totalSize));

      _emitProgress(
        AnalysisProgress(
          phase: _cancellationToken.isCancelled
              ? AnalysisPhase.cancelled
              : AnalysisPhase.complete,
          completedCategories: nonEmptyCategories.length,
          totalCategories: nonEmptyCategories.length,
          scannedItems:
              nonEmptyCategories.fold(0, (sum, c) => sum + c.itemCount),
          currentCategory: null,
          elapsed: DateTime.now().difference(startTime),
        ),
      );

      return AnalysisResult(
        categories: nonEmptyCategories,
        analyzedAt: DateTime.now(),
        systemInfo: systemInfo,
        installedApps: installedApps,
      );
    } catch (e, st) {
      throw CleanerRepositoryException(
        'Failed to analyze system',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  void _emitProgress(AnalysisProgress progress) {
    if (!_progressController.isClosed) {
      _progressController.add(progress);
    }
  }

  Future<SystemInfo> _getSystemInfo() async {
    final homeDir = _client.homeDirectory;

    // Get disk space information from the provider
    var totalDiskSpace = 0;
    var freeDiskSpace = 0;

    try {
      final diskSpace = await _diskSpaceProvider();
      totalDiskSpace = diskSpace.totalBytes;
      freeDiskSpace = diskSpace.freeBytes;
    } catch (e) {
      // If disk space provider fails, we'll use 0 values
      // The UI handles this gracefully
    }

    return SystemInfo(
      osVersion: _client.getOSVersion(),
      architecture: _client.getArchitecture(),
      homeDirectory: homeDir,
      totalDiskSpace: totalDiskSpace,
      freeDiskSpace: freeDiskSpace,
    );
  }

  List<_CategoryDefinition> _getCategoryDefinitions(SystemInfo systemInfo) {
    final definitions = <_CategoryDefinition>[
      _CategoryDefinition(
        'system_essentials',
        'System Essentials',
        'User app cache, logs, trash, and incomplete downloads',
      ),
      _CategoryDefinition(
        'macos_system_caches',
        'macOS System Caches',
        'Spotlight, fonts, photo analysis, and Safari caches',
      ),
      _CategoryDefinition(
        'browsers',
        'Browsers',
        'Safari, Chrome, Firefox, Arc, Brave, Edge, and Opera caches',
      ),
      _CategoryDefinition(
        'cloud_storage',
        'Cloud Storage',
        'Dropbox, Google Drive, OneDrive, and other cloud service caches',
      ),
      _CategoryDefinition(
        'office_apps',
        'Office Applications',
        'Microsoft Office, iWork, Mail, and Thunderbird caches',
      ),
      _CategoryDefinition(
        'developer_tools',
        'Developer Tools',
        'npm, yarn, pip, Go, Rust, Docker, and Homebrew caches',
      ),
      _CategoryDefinition(
        'virtualization',
        'Virtualization Tools',
        'VMware Fusion, Parallels, VirtualBox, and Vagrant caches',
      ),
    ];

    if (systemInfo.isArm) {
      definitions.add(
        _CategoryDefinition(
          'apple_silicon',
          'Apple Silicon Optimizations',
          'Rosetta 2 and Apple Silicon-specific caches',
        ),
      );
    }

    return definitions;
  }

  Future<List<CleanupCategory>> _scanCategories(
    SystemInfo systemInfo,
    DateTime startTime,
  ) async {
    final definitions = _getCategoryDefinitions(systemInfo);
    final categories = <CleanupCategory>[];
    var totalScanned = 0;

    // Process categories in batches
    final queue = List<_CategoryDefinition>.from(definitions);

    while (queue.isNotEmpty) {
      if (_cancellationToken.isCancelled) break;

      // Take up to maxConcurrentCategories
      final batchSize = queue.length < maxConcurrentCategories
          ? queue.length
          : maxConcurrentCategories;
      final batch = queue.sublist(0, batchSize);
      queue.removeRange(0, batchSize);

      // Update progress with current batch
      for (final def in batch) {
        _emitProgress(
          AnalysisProgress(
            phase: AnalysisPhase.scanningCategories,
            completedCategories: categories.length,
            totalCategories: definitions.length,
            scannedItems: totalScanned,
            currentCategory: def.name,
            elapsed: DateTime.now().difference(startTime),
          ),
        );
      }

      // Scan batch concurrently
      final futures = batch.map((def) => _scanCategory(def));
      final results = await Future.wait(futures);

      for (final category in results) {
        categories.add(category);
        totalScanned += category.itemCount;
      }

      _emitProgress(
        AnalysisProgress(
          phase: AnalysisPhase.scanningCategories,
          completedCategories: categories.length,
          totalCategories: definitions.length,
          scannedItems: totalScanned,
          currentCategory: null,
          elapsed: DateTime.now().difference(startTime),
        ),
      );
    }

    return categories;
  }

  Future<CleanupCategory> _scanCategory(_CategoryDefinition definition) async {
    final patterns = MacOSConstants.categoryPatterns[definition.id] ?? [];

    if (patterns.isEmpty) {
      return CleanupCategory(
        id: definition.id,
        name: definition.name,
        description: definition.description,
        items: const [],
      );
    }

    // Use the async client for efficient batch scanning
    final result = await _asyncClient.scanPatterns(
      patterns,
      options: const ScanOptions(
        maxDepth: 2, // Limit depth for performance
        maxFilesPerDirectory: 500, // Safety limit
        minFileSize: 1024, // Only files >= 1KB (skip tiny files)
      ),
      maxConcurrency: maxConcurrentPatterns,
      cancellationToken: _cancellationToken,
    );

    // Convert FileMetadata to CleanupItem
    final items = result.items
        .where((metadata) => !_isWhitelisted(metadata.path))
        .map(
          (metadata) => CleanupItem(
            path: metadata.path,
            name: _asyncClient.getFileName(metadata.path),
            sizeBytes: metadata.size,
            lastModified: metadata.lastModified,
            isWhitelisted: false,
          ),
        )
        .toList();

    return CleanupCategory(
      id: definition.id,
      name: definition.name,
      description: definition.description,
      items: items,
    );
  }

  Future<List<AppInfo>> _scanInstalledApps() async {
    // This part is less performance-critical, use the sync client
    final appPaths = _client.findInstalledApps();
    final appInfos = <AppInfo>[];

    // Process in batches to avoid overwhelming the system
    const batchSize = 10;
    for (var i = 0; i < appPaths.length; i += batchSize) {
      if (_cancellationToken.isCancelled) break;

      final end =
          (i + batchSize < appPaths.length) ? i + batchSize : appPaths.length;
      final batch = appPaths.sublist(i, end);

      final futures = batch.map((path) => _getAppInfo(path));
      final results = await Future.wait(futures);

      for (final info in results) {
        if (info != null) {
          appInfos.add(info);
        }
      }
    }

    appInfos.sort((a, b) => b.totalSize.compareTo(a.totalSize));
    return appInfos;
  }

  Future<AppInfo?> _getAppInfo(String appPath) async {
    try {
      final plistPath = '$appPath/Contents/Info.plist';

      if (!await _asyncClient.exists(plistPath)) {
        return null;
      }

      final bundleId = _client.readPlistValue(plistPath, 'CFBundleIdentifier');
      if (bundleId == null || bundleId.isEmpty) {
        return null;
      }

      final name = _client.readPlistValue(plistPath, 'CFBundleName') ??
          _asyncClient.getFileName(appPath).replaceAll('.app', '');

      // Quick check: skip apps with no related files
      final relatedPaths = await _findRelatedFiles(bundleId);

      // Get app size (async, limited depth)
      final appSize = await _asyncClient.calculateDirectorySize(
        appPath,
        maxDepth: 1, // Only top level for apps (don't scan Contents deeply)
      );

      // Calculate related files size (with limits)
      var relatedSize = 0;
      for (final path in relatedPaths.take(50)) {
        // Limit to 50 related paths
        final metadata = await _asyncClient.getMetadata(path);
        if (metadata != null) {
          relatedSize += metadata.size;
        }
      }

      return AppInfo(
        name: name,
        bundleId: bundleId,
        appPath: appPath,
        totalSize: appSize + relatedSize,
        relatedPaths: relatedPaths,
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<String>> _findRelatedFiles(String bundleId) async {
    final relatedPaths = <String>[];

    final searchLocations = [
      '${_client.homeDirectory}/Library/Preferences',
      '${_client.homeDirectory}/Library/Application Support',
      '${_client.homeDirectory}/Library/Caches',
      '${_client.homeDirectory}/Library/Logs',
    ]; // Limited to most common locations

    for (final location in searchLocations) {
      if (_cancellationToken.isCancelled) break;

      try {
        final pattern = '$location/$bundleId*';
        final files = await _asyncClient
            .findFilesStreaming(
              pattern,
              options: const ScanOptions(maxFilesPerDirectory: 10),
            )
            .map((m) => m.path)
            .toList();
        relatedPaths.addAll(files);
      } catch (_) {}
    }

    // Check for plist file
    final plistPattern =
        '${_client.homeDirectory}/Library/Preferences/$bundleId.plist';
    if (await _asyncClient.exists(plistPattern)) {
      relatedPaths.add(plistPattern);
    }

    return relatedPaths.toSet().toList();
  }

  bool _isWhitelisted(String path) {
    // TODO: Implement whitelist checking
    return false;
  }

  /// Dispose resources.
  void dispose() {
    _progressController.close();
  }
}

class _CategoryDefinition {
  _CategoryDefinition(this.id, this.name, this.description);

  final String id;
  final String name;
  final String description;
}
