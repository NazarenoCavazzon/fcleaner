import 'package:cleaner_repository/src/analysis/analysis.dart';
import 'package:cleaner_repository/src/cleaner_repository.dart';
import 'package:cleaner_repository/src/models/models.dart';
import 'package:macos_cleaner_client/macos_cleaner_client.dart';

/// {@template macos_cleaner}
/// macOS implementation of the [CleanerRepository].
///
/// Uses [OptimizedMacOSAnalyzer] for high-performance analysis
/// and [AsyncFileSystemClient] for file operations.
/// {@endtemplate}
class MacOSCleaner implements CleanerRepository {
  /// {@macro macos_cleaner}
  MacOSCleaner({
    MacOSCleanerClient? client,
    AsyncFileSystemClient? asyncClient,
    OptimizedMacOSAnalyzer? analyzer,
    DiskSpaceProvider? diskSpaceProvider,
  })  : _client = client ?? const MacOSCleanerClient(),
        _asyncClient = asyncClient ?? const AsyncFileSystemClient(),
        _analyzer = analyzer,
        _diskSpaceProvider = diskSpaceProvider;

  final MacOSCleanerClient _client;
  final AsyncFileSystemClient _asyncClient;
  OptimizedMacOSAnalyzer? _analyzer;
  final DiskSpaceProvider? _diskSpaceProvider;

  /// Get the progress stream for analysis.
  Stream<AnalysisProgress>? get analysisProgress => _analyzer?.progress;

  @override
  Future<AnalysisResult> analyze() async {
    // Create a new analyzer for each analysis
    _analyzer?.dispose();
    _analyzer = OptimizedMacOSAnalyzer(
      client: _client,
      asyncClient: _asyncClient,
      diskSpaceProvider: _diskSpaceProvider,
    );
    return _analyzer!.analyze();
  }

  @override
  CleanupResult clean({
    required AnalysisResult analysis,
    required List<String> categoryIds,
  }) {
    final startTime = DateTime.now();
    final errors = <String>[];
    var itemsCleaned = 0;
    var bytesFreed = 0;

    final itemsToDelete = analysis.getItemsToDelete(categoryIds);

    // Delete files in batches for better performance
    const batchSize = 50;
    for (var i = 0; i < itemsToDelete.length; i += batchSize) {
      final end = (i + batchSize < itemsToDelete.length)
          ? i + batchSize
          : itemsToDelete.length;
      final batch = itemsToDelete.sublist(i, end);

      for (final item in batch) {
        try {
          _client.fileSystem.delete(item.path);
          itemsCleaned++;
          bytesFreed += item.sizeBytes;
        } catch (e) {
          errors.add('Failed to clean ${item.name}: $e');
        }
      }
    }

    final duration = DateTime.now().difference(startTime);

    return CleanupResult(
      success: errors.isEmpty,
      bytesFreed: bytesFreed,
      itemsCleaned: itemsCleaned,
      duration: duration,
      errors: errors,
    );
  }

  @override
  Future<void> uninstall(String bundleId) async {
    // TODO: Implement app uninstallation
    throw UnimplementedError('App uninstallation not yet implemented');
  }

  /// Cancel the current analysis.
  void cancelAnalysis() {
    _analyzer?.cancel();
  }

  /// Dispose resources.
  void dispose() {
    _analyzer?.dispose();
    _analyzer = null;
  }
}
