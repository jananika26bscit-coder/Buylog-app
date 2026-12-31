import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:buylog/app.dart';
import 'package:buylog/screens/consumer_rights_screen.dart';

void main() {
  testWidgets('BuyLog app shell renders navigation', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const BuyLogApp());
    await tester.pumpAndSettle();

    expect(find.text('BuyLog'), findsOneWidget);
    expect(find.text('Records'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
  });

  testWidgets('Consumer rights screen lists core buyer rights', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ConsumerRightsScreen()),
    );

    expect(find.text('Consumer Purchase Rights'), findsOneWidget);
    expect(find.text('Right to Safety'), findsOneWidget);
    expect(find.text('Right to Be Informed'), findsOneWidget);
    expect(find.text('Right to Seek Redressal'), findsOneWidget);
  });
}
