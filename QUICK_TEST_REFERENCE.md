# Flutter Testing Quick Reference

## Common Commands

### Basic Test Execution
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/models/message_test.dart

# Run all tests in a directory
flutter test test/models/

# Run a specific test by name
flutter test -k "formattedTime"
```

### Advanced Testing Options
```bash
# Run tests with coverage
flutter test --coverage

# Run tests in watch mode
flutter test --watch

# Run tests with verbose output
flutter test --verbose

# Run tests in random order
flutter test --random-seed=12345

# Run tests with custom timeout (in seconds)
flutter test --timeout=30

# Run tests and exit on first failure
flutter test --bail
```

### Coverage Reports
```bash
# Generate coverage report
flutter test --coverage

# View coverage on Windows (requires lcov)
lcov --list coverage/lcov.info

# Generate HTML coverage report (requires lcov)
lcov --list coverage/lcov.info --output-file coverage/report.html
```

## Test File Organization

```
test/
├── models/
│   ├── message_test.dart      # Message model tests
│   └── user_test.dart         # User model tests
├── providers/
│   └── chat_provider_test.dart # ChatProvider tests
├── screens/                    # (For future UI tests)
├── services/                   # (For future service tests)
├── example_test.dart           # Basic test examples
└── widget_test.dart            # Widget tests
```

## Writing a Simple Test

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:yourapp/models/your_model.dart';

void main() {
  group('YourModel Tests', () {
    test('description of test', () {
      // Arrange
      final model = YourModel(value: 'test');
      
      // Act
      final result = model.getValue();
      
      // Assert
      expect(result, 'test');
    });
  });
}
```

## Test Matchers (Assertions)

```dart
// Equality
expect(actual, equals(expected));
expect(actual, == expected);

// Type checking
expect(value, isA<String>());
expect(value, isNotNull);
expect(value, isNull);

// Collections
expect(list, isEmpty);
expect(list, isNotEmpty);
expect(list, contains(item));
expect(list, hasLength(3));

// String matching
expect(string, startsWith('prefix'));
expect(string, endsWith('suffix'));
expect(string, contains('substring'));

// Numeric
expect(value, greaterThan(5));
expect(value, lessThan(10));
expect(value, isPositive);
expect(value, isNegative);

// Boolean
expect(value, isTrue);
expect(value, isFalse);

// Functions
expect(() => code(), throwsException);
expect(() => code(), throwsA(isA<CustomException>()));

// Futures
expect(future, completes);
expect(future, completion(equals(value)));
```

## Common Test Patterns

### Testing Constructors
```dart
test('creates instance with correct fields', () {
  final obj = MyClass(name: 'John', age: 30);
  
  expect(obj.name, 'John');
  expect(obj.age, 30);
});
```

### Testing Factory Methods
```dart
test('fromJson creates instance from JSON', () {
  final json = {'name': 'John', 'age': 30};
  final obj = MyClass.fromJson(json);
  
  expect(obj.name, 'John');
  expect(obj.age, 30);
});
```

### Testing Exceptions
```dart
test('throws exception on invalid input', () {
  expect(
    () => MyClass(name: ''),
    throwsException
  );
});
```

### Testing Async Code
```dart
test('async operation returns correct value', () async {
  final result = await myAsyncFunction();
  
  expect(result, 'expected_value');
});
```

### Testing with Mocks
```dart
import 'package:mockito/mockito.dart';

class MockService extends Mock implements Service {}

test('calls service correctly', () {
  final mock = MockService();
  when(mock.getData()).thenReturn('data');
  
  // Use mock
  expect(mock.getData(), 'data');
  verify(mock.getData()).called(1);
});
```

## Setup and Teardown

```dart
void main() {
  group('My Tests', () {
    setUp(() {
      // Run before each test
    });

    tearDown(() {
      // Run after each test
    });

    setUpAll(() {
      // Run once before all tests in group
    });

    tearDownAll(() {
      // Run once after all tests in group
    });

    test('example', () {
      // Your test here
    });
  });
}
```

## Test Performance Tips

1. **Isolate tests** - Each test should be independent
2. **Use mocks** - Mock external dependencies
3. **Keep tests fast** - Avoid long operations
4. **Use fixtures** - Pre-define common test data
5. **Group related tests** - Use `group()` for organization
6. **Skip slow tests** - Use `skip: true` for debugging:
   ```dart
   test('slow test', () { ... }, skip: true);
   ```

## Debugging Tests

```dart
// Print debug info
debugPrint('Debug message');

// Add breakpoint
// Click on line number in VS Code

// Run single test
flutter test -k "test_name"

// Verbose output
flutter test --verbose

// Use debugger
// Add breakpoint and run with:
flutter test --observe
```

## IDE Shortcuts (VS Code)

| Action | Shortcut |
|--------|----------|
| Run test | `Ctrl+Shift+D` |
| Debug test | `F5` |
| Run all tests | `Ctrl+Shift+T` |
| Go to test file | `Ctrl+T` |

## Resources

- [Flutter Testing Documentation](https://flutter.dev/docs/testing)
- [Flutter Test API Reference](https://api.flutter.dev/flutter/flutter_test/flutter_test-library.html)
- [Mockito Documentation](https://github.com/dart-lang/mockito)
- [Dart Testing Best Practices](https://dart.dev/guides/testing)

## Current Test Suite

**Location**: `test/`

**Files**:
- ✅ `test/models/message_test.dart` - Message model tests (50+ tests)
- ✅ `test/models/user_test.dart` - User model tests (15+ tests)
- ✅ `test/providers/chat_provider_test.dart` - ChatProvider tests (25+ tests)
- ✅ `test/widget_test_updated.dart` - Widget tests (6 tests)
- ✅ `test/example_test.dart` - Example tests (3 tests)

**Run all tests**:
```bash
flutter test
```

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Tests not found | Check files end with `_test.dart` |
| Import errors | Run `flutter pub get` |
| Timeout errors | Increase timeout: `--timeout=60` |
| Mock not working | Ensure Mock class extends `Mock` |
| Coverage missing | Run with `--coverage` flag |

---

Last Updated: January 20, 2026
SimpleChat Flutter Application
