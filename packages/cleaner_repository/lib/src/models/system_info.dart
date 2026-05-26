import 'package:equatable/equatable.dart';

/// {@template system_info}
/// Information about the current system.
/// {@endtemplate}
class SystemInfo extends Equatable {
  /// {@macro system_info}
  const SystemInfo({
    required this.osVersion,
    required this.architecture,
    required this.homeDirectory,
    required this.totalDiskSpace,
    required this.freeDiskSpace,
  });

  /// macOS version (e.g., "14.0").
  final String osVersion;

  /// CPU architecture (e.g., "arm64", "x86_64").
  final String architecture;

  /// User's home directory path.
  final String homeDirectory;

  /// Total disk space in bytes.
  final int totalDiskSpace;

  /// Free disk space in bytes.
  final int freeDiskSpace;

  /// Disk usage percentage (0.0 to 1.0), clamped to valid range.
  double get diskUsagePercentage {
    if (totalDiskSpace <= 0) return 0;
    final value = (totalDiskSpace - freeDiskSpace) / totalDiskSpace;
    // Handle NaN/Infinity and clamp to valid range
    if (value.isNaN || value.isInfinite) return 0;
    return value.clamp(0.0, 1.0);
  }

  /// Whether running on Apple Silicon (ARM).
  bool get isArm => architecture == 'arm64';

  /// Creates a copy with modified fields.
  SystemInfo copyWith({
    String? osVersion,
    String? architecture,
    String? homeDirectory,
    int? totalDiskSpace,
    int? freeDiskSpace,
  }) {
    return SystemInfo(
      osVersion: osVersion ?? this.osVersion,
      architecture: architecture ?? this.architecture,
      homeDirectory: homeDirectory ?? this.homeDirectory,
      totalDiskSpace: totalDiskSpace ?? this.totalDiskSpace,
      freeDiskSpace: freeDiskSpace ?? this.freeDiskSpace,
    );
  }

  @override
  List<Object?> get props => [
        osVersion,
        architecture,
        homeDirectory,
        totalDiskSpace,
        freeDiskSpace,
      ];
}
