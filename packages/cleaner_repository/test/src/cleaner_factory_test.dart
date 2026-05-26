import 'dart:io';

import 'package:cleaner_repository/cleaner_repository.dart';
import 'package:cleaner_repository/src/macos/macos.dart';
import 'package:test/test.dart';

void main() {
  group('CleanerFactory', () {
    test('create returns MacOSCleaner on macOS', () {
      if (Platform.isMacOS) {
        final cleaner = CleanerFactory.create();
        expect(cleaner, isA<MacOSCleaner>());
      }
    });

    test('throws UnsupportedError on unsupported platforms', () {
      // This test only runs on unsupported platforms
      if (!Platform.isMacOS) {
        expect(
          CleanerFactory.create,
          throwsA(isA<UnsupportedError>()),
        );
      }
    });
  });
}
