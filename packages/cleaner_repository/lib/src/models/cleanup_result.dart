import 'package:equatable/equatable.dart';

/// {@template cleanup_result}
/// Result of a cleanup operation.
/// {@endtemplate}
class CleanupResult extends Equatable {
  /// {@macro cleanup_result}
  const CleanupResult({
    required this.success,
    required this.bytesFreed,
    required this.itemsCleaned,
    required this.duration,
    required this.errors,
  });

  /// Creates a failure result with a single error.
  factory CleanupResult.failure(String error) {
    return CleanupResult(
      success: false,
      bytesFreed: 0,
      itemsCleaned: 0,
      duration: Duration.zero,
      errors: [error],
    );
  }

  /// Creates an empty successful result.
  factory CleanupResult.empty() {
    return const CleanupResult(
      success: true,
      bytesFreed: 0,
      itemsCleaned: 0,
      duration: Duration.zero,
      errors: [],
    );
  }

  /// Whether the cleanup was successful.
  final bool success;

  /// Total bytes freed.
  final int bytesFreed;

  /// Number of items cleaned.
  final int itemsCleaned;

  /// Time taken to perform cleanup.
  final Duration duration;

  /// List of error messages if any.
  final List<String> errors;

  /// Whether there were any errors.
  bool get hasErrors => errors.isNotEmpty;

  /// Whether cleanup partially succeeded (some items cleaned but errors occurred).
  bool get isPartialSuccess => itemsCleaned > 0 && hasErrors;

  /// Creates a copy with modified fields.
  CleanupResult copyWith({
    bool? success,
    int? bytesFreed,
    int? itemsCleaned,
    Duration? duration,
    List<String>? errors,
  }) {
    return CleanupResult(
      success: success ?? this.success,
      bytesFreed: bytesFreed ?? this.bytesFreed,
      itemsCleaned: itemsCleaned ?? this.itemsCleaned,
      duration: duration ?? this.duration,
      errors: errors ?? this.errors,
    );
  }

  @override
  List<Object?> get props => [success, bytesFreed, itemsCleaned, duration, errors];
}
