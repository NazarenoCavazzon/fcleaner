import 'package:cleaner_repository/src/cleaner_repository.dart';
import 'package:cleaner_repository/src/macos/macos_constants.dart';
import 'package:cleaner_repository/src/models/models.dart';
import 'package:macos_cleaner_client/macos_cleaner_client.dart';

/// {@template macos_analyzer}
/// Analyzes macOS system for cleanable items.
///
/// This is the business logic layer that uses the [MacOSCleanerClient]
/// to gather raw data and transforms it into domain models.
/// {@endtemplate}
class MacOSAnalyzer {
  /// {@macro macos_analyzer}
  MacOSAnalyzer({
    MacOSCleanerClient? client,
  }) : _client = client ?? const MacOSCleanerClient();

  final MacOSCleanerClient _client;

  /// Perform a full system analysis.
  Future<AnalysisResult> analyze() async {
    try {
      final systemInfo = await _getSystemInfo();
      final installedApps = await _scanInstalledApps();
      final categories = await _getCategories(systemInfo);

      return AnalysisResult(
        categories: categories,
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

  Future<List<CleanupCategory>> _getCategories(SystemInfo systemInfo) async {
    final categories = <CleanupCategory>[
      _scanCategory(
        'system_essentials',
        'System Essentials',
        'User app cache, logs, trash, and incomplete downloads',
      ),
      _scanCategory(
        'macos_system_caches',
        'macOS System Caches',
        'Spotlight, fonts, photo analysis, and Safari caches',
      ),
      _scanCategory(
        'browsers',
        'Browsers',
        'Safari, Chrome, Firefox, Arc, Brave, Edge, and Opera caches',
      ),
      _scanCategory(
        'cloud_storage',
        'Cloud Storage',
        'Dropbox, Google Drive, OneDrive, and other cloud service caches',
      ),
      _scanCategory(
        'office_apps',
        'Office Applications',
        'Microsoft Office, iWork, Mail, and Thunderbird caches',
      ),
      _scanCategory(
        'developer_tools',
        'Developer Tools',
        'npm, yarn, pip, Go, Rust, Docker, and Homebrew caches',
      ),
      _scanCategory(
        'virtualization',
        'Virtualization Tools',
        'VMware Fusion, Parallels, VirtualBox, and Vagrant caches',
      ),
      if (systemInfo.isArm)
        _scanCategory(
          'apple_silicon',
          'Apple Silicon Optimizations',
          'Rosetta 2 and Apple Silicon-specific caches',
        ),
    ];

    return categories;
  }

  CleanupCategory _scanCategory(
    String id,
    String name,
    String description,
  ) {
    final patterns = MacOSConstants.categoryPatterns[id] ?? [];
    final items = <CleanupItem>[];

    for (final pattern in patterns) {
      items.addAll(_scanPattern(pattern));
    }

    return CleanupCategory(
      id: id,
      name: name,
      description: description,
      items: items,
    );
  }

  List<CleanupItem> _scanPattern(String pattern) {
    final items = <CleanupItem>[];

    try {
      final files = _client.fileSystem.findFiles(pattern);

      for (final file in files) {
        // Skip whitelisted patterns
        if (_isWhitelisted(file)) continue;

        final size = _client.fileSystem.calculateSize(file);
        if (size == 0) continue;

        final lastModified =
            _client.fileSystem.getLastModified(file) ?? DateTime.now();

        items.add(
          CleanupItem(
            path: file,
            name: _client.fileSystem.getFileName(file),
            sizeBytes: size,
            lastModified: lastModified,
          ),
        );
      }
    } catch (_) {}

    return items;
  }

  bool _isWhitelisted(String path) {
    // TODO: Implement whitelist checking
    return false;
  }

  Future<List<AppInfo>> _scanInstalledApps() async {
    final appPaths = _client.findInstalledApps();
    final appInfos = <AppInfo>[];

    for (final path in appPaths) {
      final info = await _getAppInfo(path);
      if (info != null) {
        appInfos.add(info);
      }
    }

    appInfos.sort((a, b) => b.totalSize.compareTo(a.totalSize));
    return appInfos;
  }

  Future<AppInfo?> _getAppInfo(String appPath) async {
    try {
      final plistPath = '$appPath/Contents/Info.plist';

      if (!_client.fileSystem.exists(plistPath)) {
        return null;
      }

      final bundleId = _client.readPlistValue(plistPath, 'CFBundleIdentifier');
      if (bundleId == null || bundleId.isEmpty) {
        return null;
      }

      final name =
          _client.readPlistValue(plistPath, 'CFBundleName') ??
          _client.fileSystem.getFileName(appPath).replaceAll('.app', '');

      final relatedPaths = await _findRelatedFiles(bundleId);
      final appSize = _client.fileSystem.calculateSize(appPath);

      var relatedSize = 0;
      for (final path in relatedPaths) {
        relatedSize += _client.fileSystem.calculateSize(path);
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
      '${_client.homeDirectory}/Library/WebKit',
      '${_client.homeDirectory}/Library/HTTPStorages',
      '${_client.homeDirectory}/Library/Cookies',
      '${_client.homeDirectory}/Library/Saved Application State',
      '${_client.homeDirectory}/Library/Containers',
      '${_client.homeDirectory}/Library/Group Containers',
    ];

    for (final location in searchLocations) {
      try {
        final pattern = '$location/$bundleId*';
        final files = _client.fileSystem.findFiles(pattern);
        relatedPaths.addAll(files);
      } catch (_) {}
    }

    final plistPattern =
        '${_client.homeDirectory}/Library/Preferences/$bundleId.plist';
    if (_client.fileSystem.exists(plistPattern)) {
      relatedPaths.add(plistPattern);
    }

    return relatedPaths.toSet().toList();
  }

  Future<SystemInfo> _getSystemInfo() async {
    try {
      final homeDir = _client.homeDirectory;

      return SystemInfo(
        osVersion: _client.getOSVersion(),
        architecture: _client.getArchitecture(),
        homeDirectory: homeDir,
        totalDiskSpace: 0, // TODO: Use disk_usage package or alternative
        freeDiskSpace: 0,
      );
    } catch (e, st) {
      throw CleanerRepositoryException(
        'Failed to get system info',
        originalError: e,
        stackTrace: st,
      );
    }
  }
}
