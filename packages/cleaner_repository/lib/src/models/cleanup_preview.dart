import 'package:cleaner_repository/src/models/byte_formatter.dart';
import 'package:cleaner_repository/src/models/cleanup_item.dart';
import 'package:equatable/equatable.dart';

/// {@template category_preview}
/// Preview of items to be cleaned in a specific category.
/// {@endtemplate}
class CategoryPreview extends Equatable {
  /// {@macro category_preview}
  const CategoryPreview({
    required this.categoryId,
    required this.categoryName,
    required this.items,
  });

  /// Category identifier.
  final String categoryId;

  /// Category display name.
  final String categoryName;

  /// Items to be cleaned in this category.
  final List<CleanupItem> items;

  /// Total bytes to be freed.
  int get totalBytes => items.fold(0, (sum, item) => sum + item.sizeBytes);

  /// Number of items to be cleaned.
  int get itemCount => items.length;

  /// Human-readable size.
  String get displaySize => ByteFormatter.format(totalBytes);

  /// Short size format.
  String get displaySizeShort => ByteFormatter.formatShort(totalBytes);

  /// Items sorted by size (largest first).
  List<CleanupItem> get largestItems {
    final sorted = List<CleanupItem>.from(items)
      ..sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    return sorted;
  }

  /// Returns top N items by size.
  List<CleanupItem> topItems([int limit = 5]) =>
      largestItems.take(limit).toList();

  @override
  List<Object?> get props => [categoryId, categoryName, items];
}

/// {@template cleanup_preview}
/// Preview of a cleanup operation before execution.
/// {@endtemplate}
class CleanupPreview extends Equatable {
  /// {@macro cleanup_preview}
  const CleanupPreview({
    required this.categoryIds,
    required this.totalItems,
    required this.totalBytes,
    required this.itemsByCategory,
  });

  /// IDs of categories selected for cleanup.
  final List<String> categoryIds;

  /// Total number of items to be cleaned.
  final int totalItems;

  /// Total bytes to be freed.
  final int totalBytes;

  /// Items grouped by category.
  final Map<String, CategoryPreview> itemsByCategory;

  /// Human-readable summary.
  String get summary =>
      'Will delete $totalItems items, freeing ${ByteFormatter.format(totalBytes)}';

  /// Short summary with just the size.
  String get summaryShort => ByteFormatter.formatShort(totalBytes);

  /// Whether there are items to clean.
  bool get hasItems => totalItems > 0;

  /// Whether the preview is empty.
  bool get isEmpty => totalItems == 0;

  /// Number of categories.
  int get categoryCount => itemsByCategory.length;

  /// Categories sorted by size (largest first).
  List<CategoryPreview> get categoriesBySize {
    final categories = itemsByCategory.values.toList()
      ..sort((a, b) => b.totalBytes.compareTo(a.totalBytes));
    return categories;
  }

  @override
  List<Object?> get props => [
    categoryIds,
    totalItems,
    totalBytes,
    itemsByCategory,
  ];
}
