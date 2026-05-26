import 'package:cleaner_repository/cleaner_repository.dart';
import 'package:disk_usage/disk_usage.dart';
import 'package:fcleaner/app/app.dart';
import 'package:fcleaner/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() async {
    final cleanerRepository = CleanerFactory.create(
      diskSpaceProvider: () async {
        final results = await Future.wait([
          DiskUsage.totalSpace(),
          DiskUsage.freeSpace(),
        ]);
        return DiskSpaceInfo(
          totalBytes: results[0] ?? 0,
          freeBytes: results[1] ?? 0,
        );
      },
    );
    return App(cleanerRepository: cleanerRepository);
  });
}
