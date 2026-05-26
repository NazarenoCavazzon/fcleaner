import 'package:cleaner_repository/src/models/byte_formatter.dart';
import 'package:equatable/equatable.dart';

/// {@template app_info}
/// Information about an installed application.
/// {@endtemplate}
class AppInfo extends Equatable {
  /// {@macro app_info}
  const AppInfo({
    required this.name,
    required this.bundleId,
    required this.appPath,
    required this.totalSize,
    required this.relatedPaths,
    this.installDate,
  });

  /// Display name of the app.
  final String name;

  /// Bundle identifier (e.g., "com.apple.Safari").
  final String bundleId;

  /// Path to the .app bundle.
  final String appPath;

  /// Total size including related files.
  final int totalSize;

  /// When the app was installed/modified.
  final DateTime? installDate;

  /// Paths to related files (caches, preferences, etc.).
  final List<String> relatedPaths;

  /// Human-readable size string.
  String get displaySize => ByteFormatter.format(totalSize);

  /// Number of related files.
  int get relatedFilesCount => relatedPaths.length;

  /// Whether the app has related files.
  bool get hasRelatedFiles => relatedPaths.isNotEmpty;

  /// Creates a copy with modified fields.
  AppInfo copyWith({
    String? name,
    String? bundleId,
    String? appPath,
    int? totalSize,
    DateTime? installDate,
    List<String>? relatedPaths,
  }) {
    return AppInfo(
      name: name ?? this.name,
      bundleId: bundleId ?? this.bundleId,
      appPath: appPath ?? this.appPath,
      totalSize: totalSize ?? this.totalSize,
      installDate: installDate ?? this.installDate,
      relatedPaths: relatedPaths ?? this.relatedPaths,
    );
  }

  @override
  List<Object?> get props => [
    name,
    bundleId,
    appPath,
    totalSize,
    installDate,
    relatedPaths,
  ];
}
