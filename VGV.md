# VGV Architecture Reference - AI Optimized
Version: 1.0 | Format: Structured Reference | Target: LLM Fast Parsing

## CORE_RULES

```yaml
philosophy:
  - Scale with standards
  - 100% test coverage mandatory
  - Separation of concerns
  - Testability first
  - Layer boundaries are non-negotiable

layer_flow:
  direction: bottom_up_only
  rule: "Layer N can ONLY access Layer N-1"
  violation_check: "If Presentation touches Data directly â†’ INVALID"
```

## ARCHITECTURE_LAYERS

```
Layer 4: PRESENTATION (UI)          | Location: lib/[feature]/view/
Layer 3: BUSINESS_LOGIC (BLoC)      | Location: lib/[feature]/bloc/
Layer 2: REPOSITORY (Domain)        | Location: packages/[domain]_repository/
Layer 1: DATA (Sources)             | Location: packages/[name]_client/
```

### LAYER_1_DATA
```yaml
responsibility: Retrieve raw data from external sources
location: packages/[name]_client/
dependencies: [http, sqflite, shared_preferences, sensors, etc]
flutter_sdk: NO
exports: Raw data methods only
characteristics:
  - No domain logic
  - No business rules  
  - Reusable across projects
  - Plugin wrappers acceptable
examples: [api_client, auth_client, local_storage_client]

template: |
  class ApiClient {
    final http.Client _httpClient;
    Future<Map<String, dynamic>> getData(String id) async {
      final response = await _httpClient.get(Uri.parse('$url/$id'));
      if (response.statusCode != 200) throw ApiException();
      return jsonDecode(response.body);
    }
  }
```

### LAYER_2_REPOSITORY
```yaml
responsibility: Apply business rules to raw data
location: packages/[domain]_repository/
dependencies: [data_clients, equatable]
flutter_sdk: NO
exports: Domain models + methods
characteristics:
  - Composes 1+ data clients
  - Returns domain objects (not raw data)
  - No other repository dependencies
  - Business logic applied here
examples: [user_repository, article_repository, payment_repository]

template: |
  class UserRepository {
    final ApiClient _api;
    
    Future<User> getUser(String id) async {
      final json = await _api.getUser(id);
      return User.fromJson(json);
    }
    
    Future<List<User>> getActiveUsers() async {
      final users = await _api.getUsers();
      return users.where((u) => u.isActive).toList();
    }
  }
```

### LAYER_3_BUSINESS_LOGIC
```yaml
responsibility: Feature logic and state management
location: lib/[feature]/bloc/
dependencies: [repositories, bloc, equatable]
flutter_sdk: foundation_only
exports: [bloc, events, states]
characteristics:
  - Uses BLoC/Cubit pattern
  - Composes 1+ repositories
  - No other BLoC dependencies
  - No UI code
examples: [login_bloc, articles_bloc, profile_bloc]

template: |
  class LoginBloc extends Bloc<LoginEvent, LoginState> {
    final UserRepository _userRepo;
    
    LoginBloc({required UserRepository userRepo})
      : _userRepo = userRepo,
        super(const LoginState()) {
      on<LoginSubmitted>(_onSubmitted);
    }
    
    Future<void> _onSubmitted(LoginSubmitted event, Emitter emit) async {
      emit(state.copyWith(status: LoginStatus.loading));
      try {
        await _userRepo.logIn(state.email, state.password);
        emit(state.copyWith(status: LoginStatus.success));
      } catch (e) {
        emit(state.copyWith(status: LoginStatus.failure));
      }
    }
  }
```

### LAYER_4_PRESENTATION
```yaml
responsibility: Build UI and widget lifecycle
location: lib/[feature]/view/
dependencies: [flutter, flutter_bloc, bloc_layer]
characteristics:
  - Only talks to BLoC layer
  - No repository/data access
  - Widget building only
  - Responds to state changes
examples: [login_page, articles_view, profile_screen]

template: |
  class LoginPage extends StatelessWidget {
    @override
    Widget build(BuildContext context) {
      return BlocProvider(
        create: (_) => LoginBloc(userRepo: context.read<UserRepository>()),
        child: const LoginView(),
      );
    }
  }
  
  class LoginView extends StatelessWidget {
    @override
    Widget build(BuildContext context) {
      return BlocBuilder<LoginBloc, LoginState>(
        builder: (context, state) {
          return ElevatedButton(
            onPressed: () => context.read<LoginBloc>().add(LoginSubmitted()),
            child: Text('Login'),
          );
        },
      );
    }
  }
```

## STATE_MANAGEMENT

### BLOC_VS_CUBIT
```yaml
use_bloc_when:
  - Complex event handling
  - Need event transformers
  - Multiple events â†’ same state
  - Event history needed
  
use_cubit_when:
  - Simple state changes
  - No event transformation
  - Less boilerplate preferred
```

### STATE_PATTERNS

#### Pattern 1: Single Class + Status Enum
```yaml
use_when: "State has multiple properties that change independently"
example: |
  enum LoginStatus { initial, loading, success, failure }
  
  class LoginState extends Equatable {
    const LoginState({
      this.status = LoginStatus.initial,
      this.email = '',
      this.password = '',
    });
    
    final LoginStatus status;
    final String email;
    final String password;
    
    LoginState copyWith({LoginStatus? status, String? email, String? password}) {
      return LoginState(
        status: status ?? this.status,
        email: email ?? this.email,
        password: password ?? this.password,
      );
    }
    
    @override
    List<Object> get props => [status, email, password];
  }
```

#### Pattern 2: Sealed Classes
```yaml
use_when: "States are distinct with different properties"
example: |
  sealed class LoginState extends Equatable {}
  
  class LoginInitial extends LoginState {
    @override
    List<Object> get props => [];
  }
  
  class LoginLoading extends LoginState {
    @override
    List<Object> get props => [];
  }
  
  class LoginSuccess extends LoginState {
    final User user;
    @override
    List<Object> get props => [user];
  }
  
  class LoginFailure extends LoginState {
    final String error;
    @override
    List<Object> get props => [error];
  }
```

### EVENT_TRANSFORMERS
```yaml
debounce:
  use: Reduce API calls during typing
  duration: 300ms typical
  code: "events.debounceTime(duration).flatMap(mapper)"

throttle:
  use: Limit button spam
  duration: 1000ms typical
  code: "events.throttleTime(duration).flatMap(mapper)"

droppable:
  use: Prevent duplicate requests
  code: "events.exhaustMap(mapper)"

restartable:
  use: Cancel previous, start new
  code: "events.switchMap(mapper)"
```

## PROJECT_STRUCTURE

```
my_app/
â”œâ”€â”€ lib/
â”‚   â”œâ”€â”€ app/                          # App initialization
â”‚   â”œâ”€â”€ [feature]/
â”‚   â”‚   â”œâ”€â”€ bloc/
â”‚   â”‚   â”‚   â”œâ”€â”€ [feature]_bloc.dart
â”‚   â”‚   â”‚   â”œâ”€â”€ [feature]_event.dart
â”‚   â”‚   â”‚   â”œâ”€â”€ [feature]_state.dart
â”‚   â”‚   â”‚   â””â”€â”€ bloc.dart             # Barrel file
â”‚   â”‚   â”œâ”€â”€ view/
â”‚   â”‚   â”‚   â”œâ”€â”€ [feature]_page.dart
â”‚   â”‚   â”‚   â””â”€â”€ view.dart             # Barrel file
â”‚   â”‚   â”œâ”€â”€ widgets/
â”‚   â”‚   â”‚   â””â”€â”€ widgets.dart          # Barrel file
â”‚   â”‚   â””â”€â”€ [feature].dart            # Feature barrel
â”‚   â”œâ”€â”€ l10n/                         # Localization
â”‚   â””â”€â”€ main/
â”‚       â”œâ”€â”€ main_development.dart
â”‚       â”œâ”€â”€ main_staging.dart
â”‚       â””â”€â”€ main_production.dart
â”œâ”€â”€ packages/
â”‚   â”œâ”€â”€ [domain]_repository/
â”‚   â”‚   â”œâ”€â”€ lib/
â”‚   â”‚   â”‚   â”œâ”€â”€ src/
â”‚   â”‚   â”‚   â”‚   â”œâ”€â”€ models/
â”‚   â”‚   â”‚   â”‚   â”‚   â””â”€â”€ models.dart   # Barrel
â”‚   â”‚   â”‚   â”‚   â””â”€â”€ [domain]_repository.dart
â”‚   â”‚   â”‚   â””â”€â”€ [domain]_repository.dart  # Public API
â”‚   â”‚   â””â”€â”€ test/
â”‚   â””â”€â”€ [name]_client/
â”‚       â”œâ”€â”€ lib/
â”‚       â”‚   â”œâ”€â”€ src/
â”‚       â”‚   â”‚   â””â”€â”€ [name]_client.dart
â”‚       â”‚   â””â”€â”€ [name]_client.dart    # Public API
â”‚       â””â”€â”€ test/
â””â”€â”€ test/                             # Mirrors lib/
```

### BARREL_FILES
```yaml
purpose: Expose public API, hide implementation
rule: Every package/feature needs a barrel at root
pattern: "export 'src/filename.dart';"
benefit: Clean imports, easy refactoring

examples:
  feature: "export 'bloc/bloc.dart'; export 'view/view.dart';"
  package: "export 'src/models/models.dart'; export 'src/repository.dart';"
```

## TESTING_RULES

```yaml
coverage_target: 100%
organization: Mirror source structure
independence: Tests must not share state
pattern: AAA (Arrange, Act, Assert)
one_test_one_scenario: Each test verifies one thing

test_grouping:
  blocs: "Group by event name"
  repositories: "Group by method name"
  widgets: "Group by widget name"
```

### BLOC_TESTING
```yaml
package: bloc_test
template: |
  blocTest<LoginBloc, LoginState>(
    'description',
    build: () {
      when(() => mockRepo.method()).thenAnswer((_) async => result);
      return LoginBloc(userRepo: mockRepo);
    },
    seed: () => const LoginState(email: 'test@test.com'),
    act: (bloc) => bloc.add(const LoginSubmitted()),
    expect: () => [
      const LoginState(status: LoginStatus.loading, email: 'test@test.com'),
      const LoginState(status: LoginStatus.success, email: 'test@test.com'),
    ],
    verify: (_) {
      verify(() => mockRepo.logIn(email: 'test@test.com', password: any())).called(1);
    },
  );
```

### WIDGET_TESTING
```yaml
package: flutter_test
mock_bloc: mocktail
template: |
  testWidgets('description', (tester) async {
    when(() => mockBloc.state).thenReturn(const LoginState());
    
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: mockBloc,
          child: const LoginPage(),
        ),
      ),
    );
    
    expect(find.byType(ElevatedButton), findsOneWidget);
    
    await tester.tap(find.byType(ElevatedButton));
    
    verify(() => mockBloc.add(const LoginSubmitted())).called(1);
  });
```

### MOCKING
```yaml
package: mocktail
pattern: |
  class MockApiClient extends Mock implements ApiClient {}
  class MockUserRepository extends Mock implements UserRepository {}
  
  // In test
  setUp(() {
    apiClient = MockApiClient();
    repository = UserRepository(apiClient: apiClient);
  });
  
  test('description', () async {
    when(() => apiClient.getUser(any())).thenAnswer((_) async => {'id': '1'});
    
    final user = await repository.getUser('1');
    
    expect(user.id, equals('1'));
    verify(() => apiClient.getUser('1')).called(1);
  });
```

### TEST_BEST_PRACTICES
```yaml
do:
  - Use matchers: "expect(value, equals(expected))"
  - Type in string: "test('$MyClass does thing', () {})"
  - setUp inside group
  - Verify assertions: "expect() or verify()"
  - One assertion per test

dont:
  - Direct comparison: "expect(value == expected, true)"
  - Hard-coded types: "test('MyClass does thing', () {})"
  - setUp outside group (breaks optimization)
  - Test without assertions
  - Multiple scenarios per test
```

## CODE_CONVENTIONS

### NAMING
```yaml
classes: UpperCamelCase
variables_functions: lowerCamelCase
constants: lowerCamelCase
private: _prefixUnderscore
files: snake_case
```

### IMPORTS
```yaml
order:
  1: dart imports
  2: flutter imports
  3: package imports (alphabetical)
  4: relative imports

example: |
  import 'dart:async';
  import 'package:flutter/material.dart';
  import 'package:bloc/bloc.dart';
  import 'package:equatable/equatable.dart';
  import '../models/user.dart';
```

### FORMATTING
```yaml
max_line_length: 80
trailing_commas: required_for_multiline
const_constructors: prefer
relative_imports: within_lib_only
```

## CI_CD

### GITHUB_ACTIONS
```yaml
package: very_good_workflows
common_workflows:
  - flutter_package (tests + 100% coverage)
  - dart_package (dart-only tests)
  - semantic_pull_request (conventional commits)
  - spell_check (markdown files)

example: |
  name: ci
  on: [pull_request, push]
  jobs:
    build:
      uses: VeryGoodOpenSource/very_good_workflows/.github/workflows/flutter_package.yml@v1
      with:
        coverage_excludes: "*.g.dart"
        min_coverage: 100
```

### CODEMAGIC
```yaml
use: Mobile app deployment
features: [code_signing, store_publishing, automatic_builds]
```

## COMMON_PATTERNS

### PAGINATION
```yaml
pattern: |
  - State tracks: items, hasReachedMax, status
  - Event: ItemsFetched
  - Check hasReachedMax before fetch
  - Append to existing items
  - Set hasReachedMax when items.length < pageSize
```

### INFINITE_SCROLL
```yaml
pattern: |
  - ScrollController with listener
  - Trigger fetch at 90% scroll
  - Add loading indicator at bottom
  - Check hasReachedMax
```

### REFRESH
```yaml
pattern: |
  - RefreshIndicator onRefresh
  - Add refresh event to bloc
  - Wait for stream.firstWhere(not loading)
  - Reset pagination state
```

### FORM_VALIDATION
```yaml
package: formz
pattern: |
  - Create FormzInput subclasses
  - Override validator method
  - Use in state: Email.pure() / Email.dirty(value)
  - Check isValid: Formz.validate([email, password])
```

### ERROR_HANDLING
```yaml
pattern: |
  - Try-catch in bloc event handlers
  - Emit loading state first
  - Catch specific exceptions
  - Emit failure state with message
  - Call addError(error, stackTrace)
```

## DECISION_TREES

### When to create a package?
```
IF (data retrieval OR repository logic)
  â†’ YES, create package in packages/
ELSE IF (UI OR bloc logic)
  â†’ NO, keep in lib/
```

### Use BLoC or Cubit?
```
IF (need event transformers OR complex events OR event history)
  â†’ Use BLoC
ELSE IF (simple state changes)
  â†’ Use Cubit
```

### Single State or Sealed Classes?
```
IF (multiple properties change independently OR form-like state)
  â†’ Single class with status enum
ELSE IF (distinct states with different properties)
  â†’ Sealed classes
```

### Where does logic go?
```
IF (data transformation OR API call)
  â†’ Data Layer
ELSE IF (business rule OR validation)
  â†’ Repository Layer
ELSE IF (feature logic OR state management)
  â†’ BLoC Layer
ELSE IF (UI building OR widget lifecycle)
  â†’ Presentation Layer
```

## ANTI_PATTERNS

```yaml
never_do:
  - Skip layers: "Presentation â†’ Data directly"
  - Business logic in widgets: "Logic in build() method"
  - BLoC depends on BLoC: "LoginBloc uses ProfileBloc"
  - Repository depends on BLoC: "UserRepository needs LoginBloc"
  - Shared test state: "setUp outside group"
  - Flutter in repository: "Repository imports material.dart"
  - Mutable state: "State properties are not final"
  - Missing tests: "Code without 100% coverage"
  - Direct state modification: "state.value = newValue (use copyWith)"
  
validation_rules:
  layer_skip: "IF Presentation â†’ Data THEN INVALID"
  wrong_dependency: "IF Repository â†’ BLoC THEN INVALID"
  untested_code: "IF coverage < 100% THEN INCOMPLETE"
```

## QUICK_VALIDATION_CHECKLIST

```yaml
architecture:
  - [ ] 4 layers present
  - [ ] Data/Repo are packages
  - [ ] No layer skipping
  - [ ] Dependencies flow bottom-up

state:
  - [ ] Using BLoC/Cubit
  - [ ] States immutable
  - [ ] Proper Equatable usage
  - [ ] Event transformers where needed

structure:
  - [ ] Features by domain
  - [ ] Barrel files present
  - [ ] Tests mirror source
  - [ ] Flavors configured

testing:
  - [ ] 100% coverage
  - [ ] BLoC tests use bloc_test
  - [ ] Widget tests for screens
  - [ ] Mocks use Mocktail
  - [ ] Tests independent

quality:
  - [ ] Very Good Analysis
  - [ ] Imports organized
  - [ ] Trailing commas
  - [ ] Const constructors
  - [ ] Meaningful names

ci_cd:
  - [ ] GitHub Actions setup
  - [ ] Tests on PR
  - [ ] Coverage enforced
  - [ ] Deployments automated
```

## TOOLS_STACK

```yaml
required:
  state_management: [bloc ^8.1.0, flutter_bloc ^8.1.0]
  equality: equatable ^2.0.5
  
testing:
  unit: [flutter_test, bloc_test ^9.1.0]
  mocking: mocktail ^1.0.0
  
linting:
  rules: very_good_analysis ^5.1.0
  
generation:
  project: very_good_cli
  backend: dart_frog_cli
  
ci:
  github: very_good_workflows
  mobile: codemagic
```

## COMPLETE_FEATURE_TEMPLATE

```dart
// packages/user_repository/lib/user_repository.dart
export 'src/models/models.dart';
export 'src/user_repository.dart';

// packages/user_repository/lib/src/user_repository.dart
class UserRepository {
  UserRepository({required ApiClient apiClient}) : _apiClient = apiClient;
  final ApiClient _apiClient;
  Future<User> getUser(String id) async {
    final json = await _apiClient.getUser(id);
    return User.fromJson(json);
  }
}

// lib/login/login.dart
export 'bloc/bloc.dart';
export 'view/view.dart';

// lib/login/bloc/bloc.dart
export 'login_bloc.dart';
export 'login_event.dart';
export 'login_state.dart';

// lib/login/bloc/login_state.dart
enum LoginStatus { initial, loading, success, failure }
class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.email = '',
    this.password = '',
  });
  final LoginStatus status;
  final String email;
  final String password;
  LoginState copyWith({LoginStatus? status, String? email, String? password}) =>
    LoginState(
      status: status ?? this.status,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  @override
  List<Object> get props => [status, email, password];
}

// lib/login/bloc/login_event.dart
sealed class LoginEvent extends Equatable {
  const LoginEvent();
}
class LoginEmailChanged extends LoginEvent {
  const LoginEmailChanged(this.email);
  final String email;
  @override
  List<Object> get props => [email];
}
class LoginPasswordChanged extends LoginEvent {
  const LoginPasswordChanged(this.password);
  final String password;
  @override
  List<Object> get props => [password];
}
class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
  @override
  List<Object> get props => [];
}

// lib/login/bloc/login_bloc.dart
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required UserRepository userRepository})
    : _userRepository = userRepository,
      super(const LoginState()) {
    on<LoginEmailChanged>(_onEmailChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginSubmitted>(_onSubmitted);
  }
  final UserRepository _userRepository;
  
  void _onEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(email: event.email));
  }
  
  void _onPasswordChanged(LoginPasswordChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(password: event.password));
  }
  
  Future<void> _onSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: LoginStatus.loading));
    try {
      await _userRepository.logIn(email: state.email, password: state.password);
      emit(state.copyWith(status: LoginStatus.success));
    } catch (error, stackTrace) {
      emit(state.copyWith(status: LoginStatus.failure));
      addError(error, stackTrace);
    }
  }
}

// lib/login/view/view.dart
export 'login_page.dart';

// lib/login/view/login_page.dart
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});
  static Route<void> route() => MaterialPageRoute(builder: (_) => const LoginPage());
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(userRepository: context.read<UserRepository>()),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatelessWidget {
  const LoginView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<LoginBloc, LoginState>(
        builder: (context, state) {
          return Column(
            children: [
              TextField(
                onChanged: (email) => context.read<LoginBloc>().add(LoginEmailChanged(email)),
              ),
              TextField(
                onChanged: (password) => context.read<LoginBloc>().add(LoginPasswordChanged(password)),
              ),
              ElevatedButton(
                onPressed: state.status == LoginStatus.loading
                  ? null
                  : () => context.read<LoginBloc>().add(const LoginSubmitted()),
                child: const Text('Login'),
              ),
            ],
          );
        },
      ),
    );
  }
}

// test/login/bloc/login_bloc_test.dart
class MockUserRepository extends Mock implements UserRepository {}

void main() {
  group('LoginBloc', () {
    late UserRepository userRepository;
    setUp(() {
      userRepository = MockUserRepository();
    });
    
    test('initial state is LoginState', () {
      expect(LoginBloc(userRepository: userRepository).state, const LoginState());
    });
    
    blocTest<LoginBloc, LoginState>(
      'emits [loading, success] when login succeeds',
      build: () {
        when(() => userRepository.logIn(email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => {});
        return LoginBloc(userRepository: userRepository);
      },
      seed: () => const LoginState(email: 'test@test.com', password: 'password'),
      act: (bloc) => bloc.add(const LoginSubmitted()),
      expect: () => [
        const LoginState(status: LoginStatus.loading, email: 'test@test.com', password: 'password'),
        const LoginState(status: LoginStatus.success, email: 'test@test.com', password: 'password'),
      ],
    );
  });
}
```

## REFERENCE_LINKS
```yaml
documentation:
  - https://engineering.verygood.ventures/
  - https://bloclibrary.dev/
  - https://vgventures.github.io/news_toolkit/
  - https://dartfrog.vgv.dev/

github:
  - https://github.com/VGVentures
  - https://github.com/VeryGoodOpenSource/very_good_workflows
  - https://github.com/VeryGoodOpenSource/very_good_cli
```

---
END_OF_REFERENCE | Version: 1.0 | Format: AI_OPTIMIZED | Parsing: STRUCTURED