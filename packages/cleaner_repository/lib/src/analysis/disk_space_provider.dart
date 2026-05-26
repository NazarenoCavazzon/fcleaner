/// {@template disk_space_info}
/// Information about disk space.
/// {@endtemplate}
class DiskSpaceInfo {
  /// {@macro disk_space_info}
  const DiskSpaceInfo({
    required this.totalBytes,
    required this.freeBytes,
  });

  /// Total disk space in bytes.
  final int totalBytes;

  /// Free disk space in bytes.
  final int freeBytes;

  /// Used disk space in bytes.
  int get usedBytes => totalBytes - freeBytes;

  /// Usage percentage (0.0 to 1.0).
  double get usagePercentage => totalBytes > 0 ? usedBytes / totalBytes : 0;
}

/// {@template disk_space_provider}
/// Function type for providing disk space information.
///
/// This allows the main app (which has access to Flutter plugins)
/// to inject disk space retrieval logic into the repository layer.
/// {@endtemplate}
typedef DiskSpaceProvider = Future<DiskSpaceInfo> Function();

/// {@template default_disk_space_provider}
/// Default disk space provider that returns zeros.
/// Used when no custom provider is specified.
/// {@endtemplate}
Future<DiskSpaceInfo> defaultDiskSpaceProvider() async {
  return const DiskSpaceInfo(totalBytes: 0, freeBytes: 0);
}
