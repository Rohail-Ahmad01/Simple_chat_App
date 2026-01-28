# Unit Testing Guide for SimpleChat

This document explains how to run and use the unit tests in the SimpleChat Flutter application.

## Test Structure

The tests are organized in the following structure:

```
test/
├── models/
│   ├── message_test.dart      # Tests for the Message model
│   └── user_test.dart         # Tests for the User model
├── providers/
│   └── chat_provider_test.dart # Tests for the ChatProvider
└── widget_test_updated.dart    # Widget tests for the MyApp
```

## What's Being Tested

### 1. Message Model Tests (`message_test.dart`)
- **Constructor**: Verifies that Message instances are created correctly
- **fromFirestore factory**: Tests conversion from Firestore data with various timestamp formats
- **fromJson factory**: Tests conversion from JSON data
- **toFirestore method**: Tests serialization to Firestore format
- **formattedTime getter**: Tests time formatting (HH:mm)
- **formattedDate getter**: Tests date formatting (DD/MM/YYYY)
- **Edge cases**: Tests handling of missing fields and invalid timestamps

### 2. User Model Tests (`user_test.dart`)
- **Constructor**: Verifies User instances are created correctly
- **fromJson factory**: Tests conversion from JSON data
- **Equality**: Tests comparison between User instances
- **Data validation**: Tests handling of empty, special character, and long usernames

### 3. ChatProvider Tests (`chat_provider_test.dart`)
- **Initial state**: Verifies empty lists and null values on initialization
- **sendMessage method**: Tests message sending logic
- **Messages list management**: Tests adding and ordering messages
- **Users list management**: Tests adding and clearing users
- **Current user and room**: Tests setting and retrieving active chat context
- **Message creation**: Tests JSON parsing and formatting
- **Connection state**: Tests connection lifecycle

### 4. Widget Tests (`widget_test_updated.dart`)
- **App initialization**: Verifies MyApp renders without errors
- **Material3 design**: Tests theme configuration
- **App title**: Tests title setting
- **Debug banner**: Tests debug settings
- **Theme colors**: Tests primary color configuration

## Running Tests

### Run All Tests
```bash
flutter test
```

### Run Specific Test File
```bash
flutter test test/models/message_test.dart
```

### Run Specific Test Suite
```bash
flutter test test/models/
```

### Run Tests with Coverage
```bash
flutter test --coverage
```

### Run Tests in Watch Mode (requires `flutter_test_watch` package)
```bash
flutter test --watch
```

## Test Results Interpretation

### Successful Test Output
```
✓ TestName (XXms)
✓ All tests passed!
```

### Failed Test Output
```
✗ TestName (XXms)
  Error message here
✗ Some tests failed.
```

## Code Coverage

To measure code coverage:

1. Run tests with coverage:
   ```bash
   flutter test --coverage
   ```

2. Generate a human-readable report (requires `lcov`):
   ```bash
   # On Windows (with lcov installed)
   lcov --list coverage/lcov.info
   ```

3. The coverage data will be stored in `coverage/lcov.info`

## Adding New Tests

To add tests for new features:

1. Create a new test file in the appropriate directory:
   ```dart
   test/[feature]_test.dart
   ```

2. Follow this template:
   ```dart
   import 'package:flutter_test/flutter_test.dart';
   import 'package:simplechat/models/your_model.dart';

   void main() {
     group('YourFeature Tests', () {
       test('description of what is being tested', () {
         // Arrange: Set up test data
         final testData = 'example';

         // Act: Perform the action being tested
         final result = YourClass(data: testData);

         // Assert: Verify the result
         expect(result.property, equals(testData));
       });
     });
   }
   ```

3. Follow the AAA (Arrange-Act-Assert) pattern for clarity

## Mocking Dependencies

The tests use `mockito` for mocking dependencies. Example:

```dart
import 'package:mockito/mockito.dart';

class MockSocketService extends Mock implements SocketService {}

void main() {
  late MockSocketService mockService;

  setUp(() {
    mockService = MockSocketService();
  });

  test('example with mock', () {
    // Set up mock behavior
    when(mockService.connect(any)).thenReturn(null);

    // Use the mock
    mockService.connect('url');

    // Verify the mock was called
    verify(mockService.connect('url')).called(1);
  });
}
```

## Best Practices

1. **Isolate tests**: Each test should be independent and not rely on other tests
2. **Clear naming**: Test names should describe what is being tested
3. **Arrange-Act-Assert**: Keep tests organized with clear sections
4. **Test edge cases**: Include tests for null values, empty strings, boundary conditions
5. **Mock external dependencies**: Use mocks for services, APIs, etc.
6. **Run locally**: Always run tests locally before committing changes
7. **Maintain test coverage**: Aim for high coverage of critical business logic

## Dependencies Used

- **flutter_test**: Flutter's built-in testing framework
- **mockito**: For creating mock objects
- **build_runner**: For generating mocks (if using `@GenerateMocks`)

## Troubleshooting

### Tests Not Running
- Make sure all dependencies are installed: `flutter pub get`
- Check that test files follow the `*_test.dart` naming convention

### Import Errors
- Verify the import paths match your project structure
- Check that all classes are properly exported from their modules

### Timeout Errors
- Increase the timeout: `test('name', () async { ... }, timeout: Timeout(Duration(seconds: 30)));`

### Mock Not Working
- Ensure the mock class extends `Mock` and implements the interface
- Check that method names match exactly

## Next Steps

1. Run all tests to ensure they pass: `flutter test`
2. Add more tests for critical business logic
3. Implement integration tests for user flows
4. Set up CI/CD pipeline to run tests automatically
