import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:buylog/app.dart';
import 'package:buylog/models/purchase_record.dart';
import 'package:buylog/screens/consumer_rights_screen.dart';
import 'package:buylog/screens/purchase_receipt_screen.dart';
import 'package:buylog/utils/receipt_formatter.dart';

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

  test('ReceiptFormatter builds receipt number and plain text', () {
    final record = PurchaseRecord(
      id: '170000123456',
      itemName: 'LED Desk Lamp',
      storeName: 'BrightStore',
      category: 'Household',
      quantity: 2,
      unitPrice: 15.5,
      purchaseDate: DateTime(2026, 12, 31),
      notes: '1-year warranty card inside',
    );

    expect(ReceiptFormatter.receiptNumber(record), 'BL-20261231-123456');

    final text = ReceiptFormatter.buildPlainText(record);
    expect(text, contains('BUYLOG RECEIPT'));
    expect(text, contains('BrightStore'));
    expect(text, contains('LED Desk Lamp'));
    expect(text, contains('\$31.00'));
    expect(text, contains('1-year warranty card inside'));
  });

  testWidgets('Purchase receipt screen renders itemized details',
      (tester) async {
    final record = PurchaseRecord(
      id: '170000654321',
      itemName: 'Basmati Rice 5kg',
      storeName: 'FreshMart',
      category: 'Groceries',
      quantity: 2,
      unitPrice: 12.25,
      purchaseDate: DateTime(2026, 12, 31),
    );

    await tester.pumpWidget(
      MaterialApp(home: PurchaseReceiptScreen(record: record)),
    );

    expect(find.text('BUYLOG RECEIPT'), findsOneWidget);
    expect(find.text('BL-20261231-654321'), findsOneWidget);
    expect(find.text('FreshMart'), findsOneWidget);
    expect(find.text('Basmati Rice 5kg'), findsOneWidget);
    expect(find.text('\$24.50'), findsOneWidget);
    expect(find.text('Copy receipt text'), findsOneWidget);
  });
}
