import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:buylog/app.dart';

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
}
