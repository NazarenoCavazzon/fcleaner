# AGENTS.md - Development Guide for fcleaner

This document provides guidelines for agentic coding agents working on the fcleaner Flutter project.

## Project Overview

fcleaner is a Flutter macOS application for system cleanup and disk usage analysis. It uses the BLoC pattern for state management, follows a monorepo structure with packages (`os_cleaner`, `ui`), and uses `very_good_analysis` for code quality.

---

## Build, Lint, and Test Commands

### Dependencies
```bash
flutter pub get
```

### Running the App
```bash
# Development
flutter run -t lib/main_development.dart

# Staging
flutter run -t lib/main_staging.dart

# Production
flutter run -t lib/main_production.dart
```

### Linting & Analysis
```bash
# Run static analysis on the entire project
flutter analyze

# Analyze a specific package
flutter analyze packages/os_cleaner/
flutter analyze packages/ui/
```

### Running Tests
```bash
# Run all tests
flutter test

# Run a single test file
flutter test test/app/view/app_test.dart

# Run tests in a specific package
flutter test packages/os_cleaner/test/
flutter test packages/ui/test/

# Run a specific test by name
flutter test --name "HomeCubit"
```

### Building
```bash
# Build for macOS
flutter build macos

# Build with specific target
flutter build macos -t lib/main_production.dart
```

### Code Formatting
```bash
# Format all Dart files
dart format .

# Format specific file
dart format lib/home/cubit/home_cubit.dart
```

---

## Code Style Guidelines

### General Conventions

- **Architecture**: Follow the feature-based directory structure under `lib/`
- **State Management**: Use BLoC pattern with `flutter_bloc`
- **Package Structure**: This is a monorepo with packages in `packages/` directory
- **Localization**: Use ARB files in `lib/l10n/arb/` with code generation via `l10n.yaml`

### Naming Conventions

| Element | Convention | Example |
|---------|------------|---------|
| Files (Dart) | snake_case | `home_cubit.dart`, `app_view.dart` |
| Classes | PascalCase | `HomeCubit`, `HomeState`, `AnalysisResult` |
| Constants | camelCase | `maxFileSize`, `defaultCategory` |
| Enums | PascalCase | `HomeTab`, `AnalysisStatus` |
| Private members | prefix with `_` | `_internalState`, `_processData()` |

### Imports

- **Relative imports** for same package:
  ```dart
  import '../cubit/home_cubit.dart';
  import 'widgets/info_cards.dart';
  ```

- **Package imports** for external packages or different packages:
  ```dart
  import 'package:bloc/bloc.dart';
  import 'package:equatable/equatable.dart';
  import 'package:os_cleaner/os_cleaner.dart';
  import 'package:ui/ui.dart';
  ```

- **Order imports** alphabetically within groups, then separate groups:
  1. Dart SDK
  2. External packages
  3. Package imports
  4. Relative imports

### Formatting

- Use `dart format` for automatic formatting
- The project ignores the "lines longer than 80 chars" rule
- Generated localization files in `lib/l10n/gen/` are excluded from analysis

### Types

- Use strong typing throughout
- Prefer `final` over `var` when value doesn't change
- Use `const` constructors wherever possible
- Define types explicitly for function parameters and return values

```dart
// Good
final List<Category> categories = [];
const Duration timeout = Duration(seconds: 30);
void selectCategory(String categoryId) { ... }

// Avoid
var categories = [];
```

### Error Handling

- Use try-catch blocks for operations that may fail
- Handle specific exceptions rather than catching all exceptions
- The project allows `avoid_catches_without_on_clauses` (ignored in analysis_options)

```dart
try {
  final result = await operation();
} on FileSystemException catch (e) {
  // Handle specific exception
  log.error('File error: ${e.message}');
}
```

### BLoC Pattern

Follow these patterns for BLoC state management:

```dart
// Cubit for simpler state
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required this.osCleaner}) : super(HomeState.initial());

  void selectTab(HomeTab tab) { ... }
}

// State with Equatable
class HomeState extends Equatable {
  const HomeState({required this.selectedTab});
  
  final HomeTab selectedTab;
  
  HomeState copyWith({HomeTab? selectedTab}) {
    return HomeState(selectedTab: selectedTab ?? this.selectedTab);
  }
}
```

### Testing

- Place tests in `test/` directory mirroring the `lib/` structure
- Use `flutter_test` for widget and unit tests
- Use `mocktail` for mocking
- Use `bloc_test` for BLoC testing

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';

class MockOSCleaner extends Mock implements OSCleaner {}

void main() {
  group('HomeCubit', () {
    late HomeCubit homeCubit;
    late MockOSCleaner mockOSCleaner;

    setUp(() {
      mockOSCleaner = MockOSCleaner();
      homeCubit = HomeCubit(osCleaner: mockOSCleaner);
    });

    test('initial state is correct', () {
      expect(homeCubit.state.selectedTab, isNull);
    });
  });
}
```

### Widget Testing

- Use `flutter_test` for widget tests
- Use `WidgetTester` to pump widgets and verify behavior

---

## Project Structure

```
fcleaner/
├── lib/
│   ├── app/              # App-level configuration
│   ├── home/             # Home feature
│   ├── analyze/          # Analysis feature
│   ├── l10n/             # Localization (ARB files)
│   │   └── arb/          # ARB translation files
│   ├── main_development.dart
│   ├── main_staging.dart
│   └── main_production.dart
├── packages/
│   ├── os_cleaner/       # Core OS cleaning logic
│   └── ui/               # Shared UI components
├── test/                 # Main app tests
├── analysis_options.yaml # Analyzer configuration
└── l10n.yaml            # Localization config
```

---

## Analysis Configuration

The project uses `very_good_analysis` package with custom overrides:

- Ignores `lines_longer_than_80_chars`
- Ignores `avoid_catches_without_on_clauses`
- Ignores `public_member_api_docs` (disabled)
- Generated files in `lib/l10n/gen/` are excluded

---

## Additional Notes

- This is a Flutter project targeting macOS
- Uses Material Design 3 with custom theming
- Supports localization via ARB files
- Uses `go_router` for navigation
- Custom fonts (WorkSans) are bundled in assets
