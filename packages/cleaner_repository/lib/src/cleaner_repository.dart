import 'package:cleaner_repository/src/models/models.dart';

/// {@template cleaner_repository}
/// Abstract repository for system cleaning operations.
/// 
/// This is Layer 2 (Repository) in the VGV architecture.
/// Implementations handle platform-specific business logic.
/// {@endtemplate}
abstract class CleanerRepository {
  /// {@macro cleaner_repository}
  const CleanerRepository();

  /// Analyze the system for cleanable items.
  /// 
  /// Returns an [AnalysisResult] containing all categories
  /// and items that can be cleaned.
  Future<AnalysisResult> analyze();

  /// Clean items from the specified categories.
  /// 
  /// Takes an [analysis] result and a list of [categoryIds]
  /// to clean. Returns a [CleanupResult] with details of
  /// what was cleaned.
  CleanupResult clean({
    required AnalysisResult analysis,
    required List<String> categoryIds,
  });

  /// Uninstall an application and all its related files.
  /// 
  /// [bundleId] is the application's bundle identifier.
  Future<void> uninstall(String bundleId);
}

/// {@template cleaner_repository_exception}
/// Exception thrown by the cleaner repository.
/// {@endtemplate}
class CleanerRepositoryException implements Exception {
  /// {@macro cleaner_repository_exception}
  const CleanerRepositoryException(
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
  String toString() => 'CleanerRepositoryException: $message';
}

/// {@template permission_denied_exception}
/// Exception thrown when permission is denied for an operation.
/// {@endtemplate}
class PermissionDeniedException extends CleanerRepositoryException {
  /// {@macro permission_denied_exception}
  PermissionDeniedException(this.path) : super('Permission denied: $path');

  /// The path that was denied access.
  final String path;
}

/// {@template sudo_required_exception}
/// Exception thrown when sudo access is required.
/// {@endtemplate}
class SudoRequiredException extends CleanerRepositoryException {
  /// {@macro sudo_required_exception}
  SudoRequiredException(this.operation)
      : super('Sudo access required for: $operation');

  /// The operation that requires sudo.
  final String operation;
}
