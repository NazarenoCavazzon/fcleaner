import 'package:equatable/equatable.dart';

/// {@template analysis_progress}
/// Progress information for the analysis operation.
/// {@endtemplate}
class AnalysisProgress extends Equatable {
  /// {@macro analysis_progress}
  const AnalysisProgress({
    required this.phase,
    required this.completedCategories,
    required this.totalCategories,
    required this.scannedItems,
    required this.currentCategory,
    required this.elapsed,
  });

  /// Current analysis phase.
  final AnalysisPhase phase;

  /// Number of categories completed.
  final int completedCategories;

  /// Total number of categories to analyze.
  final int totalCategories;

  /// Total items scanned so far.
  final int scannedItems;

  /// Name of the category currently being scanned.
  final String? currentCategory;

  /// Time elapsed since analysis started.
  final Duration elapsed;

  /// Progress percentage (0.0 to 1.0), clamped to valid range.
  double get percentage {
    if (totalCategories <= 0) return 0;
    final value = completedCategories / totalCategories;
    // Clamp to 0.0-1.0 and handle NaN/Infinity
    if (value.isNaN || value.isInfinite) return 0;
    return value.clamp(0.0, 1.0);
  }

  /// Estimated time remaining.
  Duration? get estimatedTimeRemaining {
    if (percentage <= 0 || percentage >= 1) return null;
    final total = elapsed.inMilliseconds / percentage;
    // Handle potential overflow or invalid values
    if (total.isNaN || total.isInfinite) return null;
    final remaining = total - elapsed.inMilliseconds;
    if (remaining.isNaN || remaining.isInfinite || remaining < 0) return null;
    return Duration(milliseconds: remaining.toInt());
  }

  /// Human-readable progress message.
  String get message {
    switch (phase) {
      case AnalysisPhase.initializing:
        return 'Initializing...';
      case AnalysisPhase.scanningSystem:
        return 'Scanning system information...';
      case AnalysisPhase.scanningCategories:
        final category = currentCategory ?? 'categories';
        return 'Scanning $category (${completedCategories + 1}/$totalCategories)...';
      case AnalysisPhase.scanningApps:
        return 'Scanning installed applications...';
      case AnalysisPhase.processing:
        return 'Processing results...';
      case AnalysisPhase.complete:
        return 'Analysis complete';
      case AnalysisPhase.cancelled:
        return 'Analysis cancelled';
    }
  }

  AnalysisProgress copyWith({
    AnalysisPhase? phase,
    int? completedCategories,
    int? totalCategories,
    int? scannedItems,
    String? currentCategory,
    Duration? elapsed,
  }) {
    return AnalysisProgress(
      phase: phase ?? this.phase,
      completedCategories: completedCategories ?? this.completedCategories,
      totalCategories: totalCategories ?? this.totalCategories,
      scannedItems: scannedItems ?? this.scannedItems,
      currentCategory: currentCategory ?? this.currentCategory,
      elapsed: elapsed ?? this.elapsed,
    );
  }

  @override
  List<Object?> get props => [
        phase,
        completedCategories,
        totalCategories,
        scannedItems,
        currentCategory,
        elapsed,
      ];
}

/// {@template analysis_phase}
/// Phase of the analysis operation.
/// {@endtemplate}
enum AnalysisPhase {
  /// Initial setup.
  initializing,

  /// Gathering system information.
  scanningSystem,

  /// Scanning cleanup categories.
  scanningCategories,

  /// Scanning installed applications.
  scanningApps,

  /// Processing and deduplicating results.
  processing,

  /// Analysis complete.
  complete,

  /// Analysis was cancelled.
  cancelled,
}
