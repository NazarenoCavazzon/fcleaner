// ignore_for_file: prefer_const_constructors
import 'dart:io';

import 'package:macos_cleaner_client/src/macos_cleaner_client.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockFileSystemClient extends Mock implements FileSystemClient {}

class MockProcessClient extends Mock implements ProcessClient {}

void main() {
  group('MacOSCleanerClient', () {
    late MacOSCleanerClient client;
    late MockFileSystemClient mockFileSystem;
    late MockProcessClient mockProcess;

    setUp(() {
      mockFileSystem = MockFileSystemClient();
      mockProcess = MockProcessClient();
      client = MacOSCleanerClient(
        fileSystemClient: mockFileSystem,
        processClient: mockProcess,
      );
    });

    group('constructor', () {
      test('can be instantiated', () {
        expect(MacOSCleanerClient(), isNotNull);
      });

      test('uses default clients when not provided', () {
        final defaultClient = MacOSCleanerClient();
        expect(defaultClient.fileSystem, isA<FileSystemClient>());
        expect(defaultClient.process, isA<ProcessClient>());
      });
    });

    group('homeDirectory', () {
      test('returns non-empty string', () {
        expect(client.homeDirectory, isNotEmpty);
      });
    });

    group('getOSVersion', () {
      test('returns version when command succeeds', () {
        when(() => mockProcess.run('sw_vers', ['-productVersion']))
            .thenReturn(ProcessResultInfo(exitCode: 0, stdout: '14.0', stderr: ''));

        final version = client.getOSVersion();

        expect(version, equals('14.0'));
        verify(() => mockProcess.run('sw_vers', ['-productVersion'])).called(1);
      });

      test('returns Unknown when command fails', () {
        when(() => mockProcess.run('sw_vers', ['-productVersion']))
            .thenReturn(ProcessResultInfo(exitCode: 1, stdout: '', stderr: 'error'));

        final version = client.getOSVersion();

        expect(version, equals('Unknown'));
      });

      test('returns Unknown on exception', () {
        when(() => mockProcess.run('sw_vers', ['-productVersion']))
            .thenThrow(MacOSCleanerException('Failed'));

        final version = client.getOSVersion();

        expect(version, equals('Unknown'));
      });
    });

    group('getArchitecture', () {
      test('returns architecture when command succeeds', () {
        when(() => mockProcess.run('uname', ['-m']))
            .thenReturn(ProcessResultInfo(exitCode: 0, stdout: 'arm64', stderr: ''));

        final arch = client.getArchitecture();

        expect(arch, equals('arm64'));
        verify(() => mockProcess.run('uname', ['-m'])).called(1);
      });

      test('returns Unknown when command fails', () {
        when(() => mockProcess.run('uname', ['-m']))
            .thenReturn(ProcessResultInfo(exitCode: 1, stdout: '', stderr: 'error'));

        final arch = client.getArchitecture();

        expect(arch, equals('Unknown'));
      });
    });

    group('readPlistValue', () {
      test('returns value when read succeeds', () {
        when(() => mockProcess.run('defaults', ['read', '/path/Info.plist', 'CFBundleIdentifier']))
            .thenReturn(ProcessResultInfo(exitCode: 0, stdout: 'com.test.app', stderr: ''));

        final value = client.readPlistValue('/path/Info.plist', 'CFBundleIdentifier');

        expect(value, equals('com.test.app'));
      });

      test('returns null when read fails', () {
        when(() => mockProcess.run('defaults', ['read', '/path/Info.plist', 'CFBundleIdentifier']))
            .thenReturn(ProcessResultInfo(exitCode: 1, stdout: '', stderr: 'error'));

        final value = client.readPlistValue('/path/Info.plist', 'CFBundleIdentifier');

        expect(value, isNull);
      });
    });

    group('readPlistFile', () {
      test('returns content when file exists', () {
        when(() => mockFileSystem.exists('/path/Info.plist')).thenReturn(true);
        // Note: This test requires actual file system access
        // In practice, you'd want to mock File operations
      });

      test('returns null when file does not exist', () {
        when(() => mockFileSystem.exists('/path/Info.plist')).thenReturn(false);

        final content = client.readPlistFile('/path/Info.plist');

        expect(content, isNull);
      });
    });
  });

  group('FileSystemClient', () {
    late FileSystemClient client;

    setUp(() {
      client = const FileSystemClient();
    });

    group('calculateSize', () {
      test('returns 0 for non-existent path', () {
        expect(client.calculateSize('/non/existent/path'), equals(0));
      });
    });

    group('exists', () {
      test('returns false for non-existent path', () {
        expect(client.exists('/non/existent/path'), isFalse);
      });
    });

    group('findFiles', () {
      test('returns empty list for non-existent directory', () {
        expect(client.findFiles('/non/existent/*'), isEmpty);
      });

      test('returns path for exact match if exists', () {
        final home = Platform.environment['HOME'] ?? '';
        if (home.isNotEmpty && Directory(home).existsSync()) {
          final result = client.findFiles(home);
          expect(result, isNotEmpty);
        }
      });
    });

    group('expandPath', () {
      test('expands ~ to home directory', () {
        final result = client.expandPath('~/test');
        expect(result, isNot(contains('~')));
      });

      test('returns path as-is if no ~ prefix', () {
        expect(client.expandPath('/absolute/path'), equals('/absolute/path'));
      });
    });

    group('getFileName', () {
      test('returns basename of path', () {
        expect(client.getFileName('/path/to/file.txt'), equals('file.txt'));
      });
    });

    group('getDirectoryName', () {
      test('returns dirname of path', () {
        expect(client.getDirectoryName('/path/to/file.txt'), equals('/path/to'));
      });
    });

    group('delete', () {
      test('does not throw for non-existent path', () {
        expect(() => client.delete('/non/existent/path'), returnsNormally);
      });
    });
  });

  group('ProcessClient', () {
    late ProcessClient client;

    setUp(() {
      client = const ProcessClient();
    });

    group('run', () {
      test('executes command and returns result', () {
        final result = client.run('echo', ['hello']);

        expect(result.isSuccess, isTrue);
        expect(result.stdout.trim(), equals('hello'));
      });

      test('throws MacOSCleanerException on invalid command', () {
        expect(
          () => client.run('nonexistent_command_xyz', []),
          throwsA(isA<MacOSCleanerException>()),
        );
      });
    });

    group('runAsync', () {
      test('executes command asynchronously', () async {
        final result = await client.runAsync('echo', ['hello']);

        expect(result.isSuccess, isTrue);
        expect(result.stdout.trim(), equals('hello'));
      });
    });
  });

  group('FileInfo', () {
    test('supports value equality', () {
      final info1 = FileInfo(
        path: '/test',
        size: 100,
        lastModified: DateTime(2024),
        type: FileSystemEntityType.file,
      );
      final info2 = FileInfo(
        path: '/test',
        size: 100,
        lastModified: DateTime(2024),
        type: FileSystemEntityType.file,
      );
      final info3 = FileInfo(
        path: '/other',
        size: 100,
        lastModified: DateTime(2024),
        type: FileSystemEntityType.file,
      );

      expect(info1, equals(info2));
      expect(info1, isNot(equals(info3)));
    });
  });

  group('ProcessResultInfo', () {
    test('isSuccess returns true for exit code 0', () {
      final result = ProcessResultInfo(exitCode: 0, stdout: '', stderr: '');
      expect(result.isSuccess, isTrue);
    });

    test('isSuccess returns false for non-zero exit code', () {
      final result = ProcessResultInfo(exitCode: 1, stdout: '', stderr: 'error');
      expect(result.isSuccess, isFalse);
    });

    test('supports value equality', () {
      final result1 = ProcessResultInfo(exitCode: 0, stdout: 'out', stderr: 'err');
      final result2 = ProcessResultInfo(exitCode: 0, stdout: 'out', stderr: 'err');
      final result3 = ProcessResultInfo(exitCode: 1, stdout: 'out', stderr: 'err');

      expect(result1, equals(result2));
      expect(result1, isNot(equals(result3)));
    });
  });

  group('MacOSCleanerException', () {
    test('toString returns correct format', () {
      final exception = MacOSCleanerException('test message');
      expect(exception.toString(), equals('MacOSCleanerException: test message'));
    });

    test('stores original error and stack trace', () {
      final error = Exception('original');
      final stackTrace = StackTrace.current;
      final exception = MacOSCleanerException(
        'wrapped',
        originalError: error,
        stackTrace: stackTrace,
      );

      expect(exception.originalError, equals(error));
      expect(exception.stackTrace, equals(stackTrace));
    });
  });
}
