import 'package:equatable/equatable.dart';

/// {@template cleanup_item}
/// Represents a single item that can be cleaned.
/// {@endtemplate}
class CleanupItem extends Equatable {
  /// {@macro cleanup_item}
  const CleanupItem({
    required this.path,
    required this.name,
    required this.sizeBytes,
    required this.lastModified,
    this.isWhitelisted = false,
  });

  /// Full file system path.
  final String path;

  /// Display name of the item.
  final String name;

  /// Size in bytes.
  final int sizeBytes;

  /// Last modification date.
  final DateTime lastModified;

  /// Whether this item is whitelisted and should not be cleaned.
  final bool isWhitelisted;

  /// Creates a copy with modified fields.
  CleanupItem copyWith({
    String? path,
    String? name,
    int? sizeBytes,
    DateTime? lastModified,
    bool? isWhitelisted,
  }) {
    return CleanupItem(
      path: path ?? this.path,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      lastModified: lastModified ?? this.lastModified,
      isWhitelisted: isWhitelisted ?? this.isWhitelisted,
    );
  }

  @override
  List<Object?> get props => [path, name, sizeBytes, lastModified, isWhitelisted];
}
