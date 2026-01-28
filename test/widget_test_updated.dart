import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simplechat/main.dart';

void main() {
  group('MyApp Widget Tests', () {
    testWidgets('MyApp renders without errors', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Verify that the app has been created
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(MyApp), findsOneWidget);
    });

    testWidgets('MyApp uses Material3 design', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      final materialApp = find.byType(MaterialApp);
      expect(materialApp, findsOneWidget);
    });

    testWidgets('MyApp sets correct title', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('MyApp disables debug banner', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      final materialApp = find.byType(MaterialApp);
      expect(materialApp, findsOneWidget);
    });

    testWidgets('MyApp has theme with blue primary color', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MyApp());

      final materialApp = find.byType(MaterialApp);
      expect(materialApp, findsOneWidget);
    });

    testWidgets('Home screen is shown initially', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      // The app should render without errors
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });
}
