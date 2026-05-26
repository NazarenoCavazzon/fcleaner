import 'package:cleaner_repository/src/models/app_info.dart';
import 'package:cleaner_repository/src/models/cleanup_category.dart';
import 'package:cleaner_repository/src/models/cleanup_item.dart';
import 'package:cleaner_repository/src/models/cleanup_preview.dart';
import 'package:cleaner_repository/src/models/system_info.dart';
import 'package:equatable/equatable.dart';

/// {@template analysis_result}
/// Result of analyzing the system for cleanable items.
/// {@endtemplate}
class AnalysisResult extends Equatable {
  /// {@macro analysis_result}
  const AnalysisResult({
    required this.categories,
    required this.analyzedAt,
    required this.systemInfo,
    required this.installedApps,
  });

  /// Categories of cleanable items.
  final List<CleanupCategory> categories;

  /// When the analysis was performed.
  final DateTime analyzedAt;

  /// System information at time of analysis.
  final SystemInfo systemInfo;

  /// List of installed applications.
  final List<AppInfo> installedApps;

  /// Total size of all cleanable items.
  int get totalSize => categories.fold(0, (sum, cat) => sum + cat.totalSize);

  /// Total number of cleanable items.
  int get totalItems => categories.fold(0, (sum, cat) => sum + cat.itemCount);

  /// Number of categories.
  int get categoryCount => categories.length;

  /// Whether there are any cleanable items.
  bool get hasCleanableItems => totalItems > 0;

  /// Categories that have items to clean.
  List<CleanupCategory> get nonEmptyCategories =>
      categories.where((cat) => cat.isNotEmpty).toList();

  /// Get items to delete for specific category IDs.
  List<CleanupItem> getItemsToDelete(List<String> categoryIds) {
    return categories
        .where((cat) => categoryIds.contains(cat.id))
        .expand((cat) => cat.items)
        .where((item) => !item.isWhitelisted)
        .toList();
  }

  /// Get total size to free for specific category IDs.
  int getTotalSizeToFree(List<String> categoryIds) {
    return getItemsToDelete(
      categoryIds,
    ).fold(0, (sum, item) => sum + item.sizeBytes);
  }

  /// Get total items to delete for specific category IDs.
  int getTotalItemsToDelete(List<String> categoryIds) {
    return getItemsToDelete(categoryIds).length;
  }

  /// Get a preview of cleanup for specific category IDs.
  CleanupPreview getPreview(List<String> categoryIds) {
    final items = getItemsToDelete(categoryIds);
    final itemsByCategory = _groupByCategory(items, categoryIds);

    return CleanupPreview(
      categoryIds: categoryIds,
      totalItems: items.length,
      totalBytes: items.fold(0, (sum, item) => sum + item.sizeBytes),
      itemsByCategory: itemsByCategory,
    );
  }

  Map<String, CategoryPreview> _groupByCategory(
    List<CleanupItem> items,
    List<String> categoryIds,
  ) {
    final grouped = <String, CategoryPreview>{};

    for (final categoryId in categoryIds) {
      final category = categories.firstWhere(
        (cat) => cat.id == categoryId,
        orElse: () => const CleanupCategory(
          id: '',
          name: '',
          description: '',
          items: [],
        ),
      );

      if (category.id.isEmpty) continue;

      final categoryItems = items
          .where((item) => category.items.any((ci) => ci.path == item.path))
          .toList();

      if (categoryItems.isNotEmpty) {
        grouped[categoryId] = CategoryPreview(
          categoryId: category.id,
          categoryName: category.name,
          items: categoryItems,
        );
      }
    }

    return grouped;
  }

  /// Creates a copy with modified fields.
  AnalysisResult copyWith({
    List<CleanupCategory>? categories,
    DateTime? analyzedAt,
    SystemInfo? systemInfo,
    List<AppInfo>? installedApps,
  }) {
    return AnalysisResult(
      categories: categories ?? this.categories,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      systemInfo: systemInfo ?? this.systemInfo,
      installedApps: installedApps ?? this.installedApps,
    );
  }

  @override
  List<Object?> get props => [
    categories,
    analyzedAt,
    systemInfo,
    installedApps,
  ];
}
