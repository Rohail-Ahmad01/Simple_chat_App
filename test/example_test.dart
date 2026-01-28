import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Example Tests', () {
    test('basic arithmetic test', () {
      final result = 2 + 2;
      expect(result, equals(4));
    });

    test('string concatenation test', () {
      final result = 'Hello' + ' ' + 'World';
      expect(result, equals('Hello World'));
    });

    test('list operations test', () {
      final list = <int>[1, 2, 3];
      list.add(4);
      expect(list.length, equals(4));
      expect(list.last, equals(4));
    });
  });
}
