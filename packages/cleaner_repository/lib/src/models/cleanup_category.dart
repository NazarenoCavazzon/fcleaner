import 'package:cleaner_repository/src/models/cleanup_item.dart';
import 'package:equatable/equatable.dart';

/// {@template cleanup_category}
/// A category of items that can be cleaned (e.g., Browser Caches, System Logs).
/// {@endtemplate}
class CleanupCategory extends Equatable {
  /// {@macro cleanup_category}
  const CleanupCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.items,
  });

  /// Unique identifier for the category.
  final String id;

  /// Display name of the category.
  final String name;

  /// Human-readable description.
  final String description;

  /// List of items in this category.
  final List<CleanupItem> items;

  /// Total size of all items in bytes.
  int get totalSize => items.fold(0, (sum, item) => sum + item.sizeBytes);

  /// Number of items in the category.
  int get itemCount => items.length;

  /// Whether the category has no items.
  bool get isEmpty => items.isEmpty;

  /// Whether the category has items.
  bool get isNotEmpty => items.isNotEmpty;

  /// Creates a copy with modified fields.
  CleanupCategory copyWith({
    String? id,
    String? name,
    String? description,
    List<CleanupItem>? items,
  }) {
    return CleanupCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [id, name, description, items];
}
