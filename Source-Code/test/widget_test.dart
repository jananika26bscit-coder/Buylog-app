import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:buylog/app.dart';
import 'package:buylog/models/monthly_summary.dart';
import 'package:buylog/models/payment_detail.dart';
import 'package:buylog/models/purchase_record.dart';
import 'package:buylog/models/return_record.dart';
import 'package:buylog/models/warranty_record.dart';
import 'package:buylog/providers/payment_controller.dart';
import 'package:buylog/providers/purchase_book_controller.dart';
import 'package:buylog/providers/return_controller.dart';
import 'package:buylog/providers/warranty_controller.dart';
import 'package:buylog/screens/bill_validity_screen.dart';
import 'package:buylog/screens/category_receipts_screen.dart';
import 'package:buylog/screens/complete_report_screen.dart';
import 'package:buylog/screens/complaint_letter_screen.dart';
import 'package:buylog/screens/consumer_laws_screen.dart';
import 'package:buylog/screens/consumer_rights_screen.dart';
import 'package:buylog/screens/defective_rights_screen.dart';
import 'package:buylog/screens/delivery_tracker_screen.dart';
import 'package:buylog/screens/digital_invoice_screen.dart';
import 'package:buylog/screens/exchange_request_screen.dart';
import 'package:buylog/screens/expense_report_screen.dart';
import 'package:buylog/screens/invoice_detail_screen.dart';
import 'package:buylog/screens/invoice_organizer_screen.dart';
import 'package:buylog/screens/lost_receipt_screen.dart';
import 'package:buylog/screens/monthly_history_screen.dart';
import 'package:buylog/screens/payment_confirmation_screen.dart';
import 'package:buylog/screens/payment_details_screen.dart';
import 'package:buylog/screens/purchase_receipt_screen.dart';
import 'package:buylog/screens/refund_policies_screen.dart';
import 'package:buylog/screens/return_record_screen.dart';
import 'package:buylog/screens/summary_screen.dart';
import 'package:buylog/screens/warranty_record_screen.dart';
import 'package:buylog/utils/bill_validator.dart';
import 'package:buylog/utils/complete_report_builder.dart';
import 'package:buylog/utils/complaint_letter_builder.dart';
import 'package:buylog/utils/defective_rights_checker.dart';
import 'package:buylog/utils/digital_invoice_formatter.dart';
import 'package:buylog/utils/exchange_request_builder.dart';
import 'package:buylog/utils/expense_report_builder.dart';
import 'package:buylog/utils/invoice_inspector.dart';
import 'package:buylog/utils/invoice_organizer.dart';
import 'package:buylog/utils/lost_receipt_declaration_builder.dart';
import 'package:buylog/utils/order_tracker.dart';
import 'package:buylog/utils/purchase_summary_builder.dart';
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

  test('Online purchase fields serialize and remain backward compatible', () {
    final legacy = PurchaseRecord.fromJson(<String, dynamic>{
      'id': '1',
      'itemName': 'Milk',
      'storeName': 'Local Shop',
      'category': 'Groceries',
      'quantity': 1,
      'unitPrice': 3.5,
      'purchaseDate': '2026-12-30T10:00:00.000',
    });
    expect(legacy.isOnline, isFalse);
    expect(legacy.platform, '');
    expect(legacy.orderId, '');
    expect(legacy.isPendingDelivery, isFalse);

    final online = PurchaseRecord(
      id: '2',
      itemName: 'Bluetooth Speaker',
      storeName: 'AudioHub',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 49.0,
      purchaseDate: DateTime(2026, 12, 31),
      isOnline: true,
      platform: 'Amazon',
      orderId: 'OD-998877',
      trackingStatus: 'Shipped',
    );
    final decoded = PurchaseRecord.fromJson(online.toJson());
    expect(decoded.isOnline, isTrue);
    expect(decoded.platform, 'Amazon');
    expect(decoded.orderId, 'OD-998877');
    expect(decoded.trackingStatus, 'Shipped');
    expect(decoded.isPendingDelivery, isTrue);
  });

  test('Controller tracks online spend and delivery status updates', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    final onlineOrder = PurchaseRecord(
      id: '10',
      itemName: 'Mechanical Keyboard',
      storeName: 'KeyZone',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 80.0,
      purchaseDate: DateTime(2026, 12, 31),
      isOnline: true,
      platform: 'Flipkart',
      orderId: 'FK-1234',
      trackingStatus: 'Ordered',
    );

    await controller.addRecord(onlineOrder);
    expect(controller.onlineEntries, 1);
    expect(controller.onlineSpent, 80.0);
    expect(controller.pendingOnlineDeliveries, 1);

    await controller.updateRecord(
      onlineOrder.copyWith(trackingStatus: 'Delivered'),
    );
    expect(controller.pendingOnlineDeliveries, 0);
    expect(controller.onlineRecords.single.trackingStatus, 'Delivered');
  });

  testWidgets('Online receipt displays platform, order ID, and status',
      (tester) async {
    final record = PurchaseRecord(
      id: '170000111222',
      itemName: 'USB-C Hub',
      storeName: 'TechDirect',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 29.99,
      purchaseDate: DateTime(2026, 12, 31),
      isOnline: true,
      platform: 'Amazon',
      orderId: 'AMZ-7788',
      trackingStatus: 'Out for Delivery',
    );

    await tester.pumpWidget(
      MaterialApp(home: PurchaseReceiptScreen(record: record)),
    );

    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Amazon'), findsOneWidget);
    expect(find.text('AMZ-7788'), findsOneWidget);
    expect(find.text('Out for Delivery'), findsOneWidget);
  });

  test('MonthlyPurchaseSummary groups records newest month first', () {
    final records = <PurchaseRecord>[
      PurchaseRecord(
        id: '1',
        itemName: 'Rice',
        storeName: 'FreshMart',
        category: 'Groceries',
        quantity: 2,
        unitPrice: 10.0,
        purchaseDate: DateTime(2026, 11, 15),
      ),
      PurchaseRecord(
        id: '2',
        itemName: 'Mouse',
        storeName: 'TechShop',
        category: 'Electronics',
        quantity: 1,
        unitPrice: 25.0,
        purchaseDate: DateTime(2026, 12, 5),
        isOnline: true,
      ),
      PurchaseRecord(
        id: '3',
        itemName: 'Notebook',
        storeName: 'PaperCo',
        category: 'Stationery',
        quantity: 3,
        unitPrice: 4.0,
        purchaseDate: DateTime(2026, 12, 20),
      ),
    ];

    final summaries = MonthlyPurchaseSummary.groupByMonth(records);
    expect(summaries.length, 2);
    expect(summaries.first.monthKey, '2026-12');
    expect(summaries.first.label, 'December 2026');
    expect(summaries.first.entryCount, 2);
    expect(summaries.first.totalItems, 4);
    expect(summaries.first.onlineCount, 1);
    expect(summaries.first.totalSpent, 37.0);
    expect(summaries.last.monthKey, '2026-11');
    expect(summaries.last.totalSpent, 20.0);
  });

  testWidgets('Monthly history screen shows grouped monthly overview',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    await controller.addRecord(
      PurchaseRecord(
        id: '101',
        itemName: 'Backpack',
        storeName: 'TravelGear',
        category: 'Other',
        quantity: 1,
        unitPrice: 45.0,
        purchaseDate: DateTime(2026, 12, 12),
      ),
    );
    await controller.addRecord(
      PurchaseRecord(
        id: '102',
        itemName: 'Coffee Beans',
        storeName: 'RoastHouse',
        category: 'Groceries',
        quantity: 2,
        unitPrice: 8.5,
        purchaseDate: DateTime(2026, 11, 4),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: MonthlyHistoryScreen(controller: controller)),
    );

    expect(find.text('Monthly Purchase History'), findsOneWidget);
    expect(find.text('2 months tracked'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('\$45.00'), findsOneWidget);
    expect(find.text('\$17.00'), findsOneWidget);
  });

  test('BillValidator flags mismatches and validates matching bills', () {
    final valid = BillValidator.validate(
      sellerName: 'FreshMart',
      billNumber: 'INV-2026-009',
      billDate: DateTime(2026, 12, 30),
      quantity: 2,
      unitPrice: 10.0,
      taxAmount: 2.0,
      discountAmount: 1.0,
      declaredTotal: 21.0,
      referenceDate: DateTime(2026, 12, 31),
    );
    expect(valid.isValid, isTrue);
    expect(valid.statusLabel, 'Valid');
    expect(valid.score, 100);

    final invalid = BillValidator.validate(
      sellerName: 'FreshMart',
      billNumber: 'INV-2026-010',
      billDate: DateTime(2027, 1, 5),
      quantity: 2,
      unitPrice: 10.0,
      declaredTotal: 25.0,
      referenceDate: DateTime(2026, 12, 31),
    );
    expect(invalid.isValid, isFalse);
    expect(invalid.statusLabel, 'Invalid');
    expect(invalid.errorCount, greaterThanOrEqualTo(2));

    final onlineWarning = BillValidator.validate(
      sellerName: 'WebShop',
      billNumber: 'ORD-2026-11',
      billDate: DateTime(2026, 12, 30),
      quantity: 1,
      unitPrice: 15.0,
      declaredTotal: 15.0,
      isOnline: true,
      referenceDate: DateTime(2026, 12, 31),
    );
    expect(onlineWarning.isValid, isTrue);
    expect(onlineWarning.statusLabel, 'Needs Review');
    expect(onlineWarning.warningCount, 1);
  });

  testWidgets('Bill validity screen shows report for prefilled record',
      (tester) async {
    final record = PurchaseRecord(
      id: '170000889900',
      itemName: 'Electric Kettle',
      storeName: 'HomeAppliances',
      category: 'Household',
      quantity: 1,
      unitPrice: 35.0,
      purchaseDate: DateTime(2026, 12, 29),
    );

    await tester.pumpWidget(
      MaterialApp(home: BillValidityScreen(initialRecord: record)),
    );

    expect(find.text('Bill Validity Checker'), findsOneWidget);
    expect(find.text('Result: Valid (100/100)'), findsOneWidget);
  });

  test('InvoiceOrganizer filters, sorts, and groups shopping invoices', () {
    final records = <PurchaseRecord>[
      PurchaseRecord(
        id: '100001',
        itemName: 'Running Shoes',
        storeName: 'SportHub',
        category: 'Clothing',
        quantity: 1,
        unitPrice: 60.0,
        purchaseDate: DateTime(2026, 12, 10),
        isOnline: true,
        orderId: 'SP-99',
      ),
      PurchaseRecord(
        id: '100002',
        itemName: 'Pasta Pack',
        storeName: 'FreshMart',
        category: 'Groceries',
        quantity: 2,
        unitPrice: 5.0,
        purchaseDate: DateTime(2026, 12, 20),
      ),
      PurchaseRecord(
        id: '100003',
        itemName: 'Winter Jacket',
        storeName: 'SportHub',
        category: 'Clothing',
        quantity: 1,
        unitPrice: 90.0,
        purchaseDate: DateTime(2026, 11, 5),
      ),
    ];

    final byOrder = InvoiceOrganizer.filterAndSort(records, query: 'SP-99');
    expect(byOrder.length, 1);
    expect(byOrder.single.itemName, 'Running Shoes');

    final highestFirst = InvoiceOrganizer.filterAndSort(
      records,
      sortBy: InvoiceSortBy.highestAmount,
    );
    expect(highestFirst.first.itemName, 'Winter Jacket');

    final byStore = InvoiceOrganizer.groupInvoices(
      records,
      groupBy: InvoiceGroupBy.store,
    );
    expect(byStore.first.title, 'SportHub');
    expect(byStore.first.count, 2);
    expect(byStore.first.totalAmount, 150.0);

    final byChannel = InvoiceOrganizer.groupInvoices(
      records,
      groupBy: InvoiceGroupBy.channel,
    );
    expect(byChannel.map((f) => f.title), contains('Online Orders'));
    expect(byChannel.map((f) => f.title), contains('In-store Receipts'));
  });

  testWidgets('Invoice organizer screen displays folders and counts',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    await controller.addRecord(
      PurchaseRecord(
        id: '200001',
        itemName: 'Blender',
        storeName: 'HomeMart',
        category: 'Household',
        quantity: 1,
        unitPrice: 40.0,
        purchaseDate: DateTime(2026, 12, 18),
      ),
    );
    await controller.addRecord(
      PurchaseRecord(
        id: '200002',
        itemName: 'Headphones',
        storeName: 'AudioShop',
        category: 'Electronics',
        quantity: 1,
        unitPrice: 75.0,
        purchaseDate: DateTime(2026, 12, 22),
        isOnline: true,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: InvoiceOrganizerScreen(controller: controller)),
    );

    expect(find.text('Shopping Invoices'), findsOneWidget);
    expect(find.text('2 invoices in 2 folders'), findsOneWidget);
    expect(find.text('Household'), findsOneWidget);
    expect(find.text('Electronics'), findsOneWidget);
  });

  test('WarrantyRecord calculates expiry, status, and plain text', () {
    final warranty = WarrantyRecord(
      id: '30000123456',
      purchaseId: '10',
      itemName: 'Smart TV',
      storeName: 'ElectroWorld',
      purchaseDate: DateTime(2024, 1, 31),
      durationMonths: 1,
      serialNumber: 'SN-TV-99',
      providerName: 'BrandCare',
      termsNotes: 'Parts and labor',
    );

    // 2024 is a leap year -> Jan 31 + 1 month clamps to Feb 29.
    expect(warranty.expiryDate, DateTime(2024, 2, 29));
    expect(warranty.warrantyCode, 'WR-20240131-123456');
    expect(
      warranty.status(referenceDate: DateTime(2024, 1, 15)),
      WarrantyStatus.active,
    );
    expect(
      warranty.status(referenceDate: DateTime(2024, 2, 10)),
      WarrantyStatus.expiringSoon,
    );
    expect(
      warranty.status(referenceDate: DateTime(2024, 3, 5)),
      WarrantyStatus.expired,
    );

    final decoded = WarrantyRecord.fromJson(warranty.toJson());
    expect(decoded.serialNumber, 'SN-TV-99');
    expect(decoded.durationMonths, 1);

    final cert = warranty.buildPlainText(referenceDate: DateTime(2024, 2, 10));
    expect(cert, contains('BUYLOG WARRANTY RECORD'));
    expect(cert, contains('SN-TV-99'));
    expect(cert, contains('Expiring Soon'));
  });

  test('WarrantyController saves and counts warranties', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = WarrantyController();
    final record = WarrantyRecord(
      id: '400001',
      purchaseId: 'p-1',
      itemName: 'Microwave',
      storeName: 'KitchenHub',
      purchaseDate: DateTime(2026, 12, 1),
      durationMonths: 12,
    );

    await controller.addRecord(record);
    expect(controller.records.length, 1);
    expect(controller.findForPurchase('p-1')?.itemName, 'Microwave');
    expect(
      controller.activeCount(referenceDate: DateTime(2026, 12, 31)),
      1,
    );
  });

  testWidgets('Warranty record screen prefills from purchase record',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final purchase = PurchaseRecord(
      id: '500001',
      itemName: 'Laptop',
      storeName: 'TechPlaza',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 999.0,
      purchaseDate: DateTime(2026, 12, 20),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: WarrantyRecordScreen(
          controller: WarrantyController(),
          initialPurchase: purchase,
        ),
      ),
    );

    expect(find.text('Warranty Records'), findsOneWidget);
    expect(find.text('Laptop'), findsOneWidget);
    expect(find.text('TechPlaza'), findsOneWidget);
    expect(find.text('Saved warranties (0)'), findsOneWidget);
  });

  testWidgets('Refund policies screen explains core refund topics',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RefundPoliciesScreen()),
    );

    expect(find.text('Refund Policies Guide'), findsOneWidget);
    expect(find.text('Return & Refund Windows'), findsOneWidget);
    expect(find.text('Refund Methods & Timelines'), findsOneWidget);
    expect(find.text('Non-Refundable Items'), findsOneWidget);
  });

  test('ReturnRecord serializes and ReturnController tracks refunds', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final record = ReturnRecord(
      id: '60000123456',
      purchaseId: 'p-10',
      itemName: 'Wireless Earbuds',
      storeName: 'SoundMart',
      returnDate: DateTime(2026, 12, 31),
      reason: 'Defective / Damaged',
      refundMethod: 'Original Payment Method',
      refundAmount: 55.0,
      trackingNote: 'RMA-442',
    );

    expect(record.returnCode, 'RT-20261231-123456');
    expect(record.isOpen, isTrue);

    final decoded = ReturnRecord.fromJson(record.toJson());
    expect(decoded.trackingNote, 'RMA-442');
    expect(decoded.refundAmount, 55.0);

    final slip = record.buildPlainText();
    expect(slip, contains('BUYLOG RETURN RECORD'));
    expect(slip, contains('\$55.00'));

    final controller = ReturnController();
    await controller.addRecord(record);
    expect(controller.openCount, 1);
    expect(controller.pendingRefundAmount, 55.0);
    expect(controller.totalRefunded, 0.0);

    await controller.updateRecord(record.copyWith(status: 'Refunded'));
    expect(controller.openCount, 0);
    expect(controller.totalRefunded, 55.0);
  });

  testWidgets('Return record screen prefills from purchase record',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final purchase = PurchaseRecord(
      id: '700001',
      itemName: 'Jacket',
      storeName: 'WearWell',
      category: 'Clothing',
      quantity: 1,
      unitPrice: 65.0,
      purchaseDate: DateTime(2026, 12, 20),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ReturnRecordScreen(
          controller: ReturnController(),
          initialPurchase: purchase,
        ),
      ),
    );

    expect(find.text('Product Return Records'), findsOneWidget);
    expect(find.text('Jacket'), findsOneWidget);
    expect(find.text('WearWell'), findsOneWidget);
    expect(find.text('65.00'), findsOneWidget);
  });

  test('PaymentDetail serializes safely and controller aggregates spend',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final payment = PaymentDetail(
      id: '80000123456',
      purchaseId: 'p-22',
      itemName: 'Monitor',
      method: 'UPI',
      provider: 'GPay',
      maskedReference: '**** 7890',
      transactionId: 'UTR1234567',
      amount: 199.99,
      paymentDate: DateTime(2026, 12, 31),
    );

    expect(payment.paymentCode, 'PM-20261231-123456');
    final decoded = PaymentDetail.fromJson(payment.toJson());
    expect(decoded.maskedReference, '**** 7890');
    expect(decoded.transactionId, 'UTR1234567');

    final controller = PaymentController();
    await controller.addRecord(payment);
    expect(controller.totalPaid, 199.99);
    expect(controller.methodBreakdown['UPI'], 199.99);
    expect(controller.pendingCount, 0);
  });

  testWidgets('Payment details screen shows privacy notice and prefill',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final purchase = PurchaseRecord(
      id: '900001',
      itemName: 'Power Bank',
      storeName: 'ChargeHub',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 30.0,
      purchaseDate: DateTime(2026, 12, 28),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: PaymentDetailsScreen(
          controller: PaymentController(),
          initialPurchase: purchase,
        ),
      ),
    );

    expect(find.text('Digital Payment Details'), findsOneWidget);
    expect(find.textContaining('Never enter full card numbers'), findsOneWidget);
    expect(find.text('Power Bank'), findsOneWidget);
    expect(find.text('30.00'), findsOneWidget);
  });

  test('PurchaseSummaryBuilder computes breakdowns and plain-text report', () {
    final records = <PurchaseRecord>[
      PurchaseRecord(
        id: '1',
        itemName: 'Laptop Stand',
        storeName: 'TechHub',
        category: 'Electronics',
        quantity: 1,
        unitPrice: 50.0,
        purchaseDate: DateTime(2026, 12, 10),
        isOnline: true,
      ),
      PurchaseRecord(
        id: '2',
        itemName: 'Rice Bag',
        storeName: 'FreshMart',
        category: 'Groceries',
        quantity: 2,
        unitPrice: 12.5,
        purchaseDate: DateTime(2026, 12, 15),
      ),
      PurchaseRecord(
        id: '3',
        itemName: 'USB Cable',
        storeName: 'TechHub',
        category: 'Electronics',
        quantity: 2,
        unitPrice: 12.5,
        purchaseDate: DateTime(2026, 12, 20),
        isOnline: true,
      ),
    ];

    final report = PurchaseSummaryBuilder.build(records);
    expect(report.totalEntries, 3);
    expect(report.totalUnits, 5);
    expect(report.totalSpent, 100.0);
    expect(report.onlineCount, 2);
    expect(report.onlineSpent, 75.0);
    expect(report.inStoreCount, 1);
    expect(report.highestPurchase?.itemName, 'Laptop Stand');
    expect(report.categoryBreakdown.first.label, 'Electronics');
    expect(report.topStores.first.label, 'TechHub');

    final text = report.buildPlainText(generatedAt: DateTime(2026, 12, 31));
    expect(text, contains('BUYLOG PURCHASE SUMMARY'));
    expect(text, contains('Electronics: \$75.00'));
    expect(text, contains('TechHub: \$75.00'));
  });

  testWidgets('Summary screen displays category breakdown and report actions',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    await controller.addRecord(
      PurchaseRecord(
        id: '11',
        itemName: 'Coffee Maker',
        storeName: 'HomeZone',
        category: 'Household',
        quantity: 1,
        unitPrice: 60.0,
        purchaseDate: DateTime(2026, 12, 29),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: SummaryScreen(controller: controller)),
    );

    expect(find.text('Generate report'), findsOneWidget);
    expect(find.text('Copy summary'), findsOneWidget);
    expect(find.text('Category breakdown'), findsOneWidget);
    expect(find.text('Top stores'), findsOneWidget);
  });

  test('InvoiceInspector checks completeness and online order metadata', () {
    final complete = PurchaseRecord(
      id: '123456',
      itemName: 'Air Purifier',
      storeName: 'CleanAir',
      category: 'Household',
      quantity: 1,
      unitPrice: 120.0,
      purchaseDate: DateTime(2026, 12, 31),
      isOnline: true,
      platform: 'Amazon',
      orderId: 'AMZ-001',
      trackingStatus: 'Delivered',
      notes: '2-year warranty included',
    );

    final completeReport = InvoiceInspector.inspect(
      complete,
      hasWarrantyLink: true,
      hasPaymentLink: true,
    );
    expect(completeReport.completenessPercent, 100);
    expect(completeReport.readinessLabel, 'Complete');
    expect(completeReport.mathMatches, isTrue);
    expect(completeReport.hasWarrantyLink, isTrue);
    expect(completeReport.buildPlainText(), contains('BUYLOG INVOICE INSPECTION'));

    final missingOnline = PurchaseRecord(
      id: '654321',
      itemName: 'Mouse Pad',
      storeName: 'DeskCo',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 15.0,
      purchaseDate: DateTime(2026, 12, 30),
      isOnline: true,
    );
    final partialReport = InvoiceInspector.inspect(missingOnline);
    expect(partialReport.missingCount, 3);
    expect(partialReport.completenessPercent, lessThan(100));
  });

  testWidgets('Invoice detail screen renders readiness and field checks',
      (tester) async {
    final record = PurchaseRecord(
      id: '777888',
      itemName: 'Desk Chair',
      storeName: 'OfficePlus',
      category: 'Household',
      quantity: 1,
      unitPrice: 150.0,
      purchaseDate: DateTime(2026, 12, 27),
      notes: 'Invoice checked at counter',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: InvoiceDetailScreen(
          record: record,
          hasPaymentLink: true,
        ),
      ),
    );

    expect(find.text('Invoice Details'), findsOneWidget);
    expect(find.text('BL-20261227-777888'), findsOneWidget);
    expect(find.text('Status: Complete (100%)'), findsOneWidget);
    expect(find.text('Field-by-field check'), findsOneWidget);
  });

  test('ComplaintLetterBuilder drafts formal letter from purchase record', () {
    final record = PurchaseRecord(
      id: '334455',
      itemName: 'Smart Watch',
      storeName: 'GadgetStore',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 129.0,
      purchaseDate: DateTime(2026, 12, 15),
      isOnline: true,
      orderId: 'ORD-5566',
    );

    final letter = ComplaintLetterBuilder.buildFromPurchase(
      record,
      customerName: 'Asha',
      contactInfo: 'asha@example.com',
      issueType: 'Defective / Damaged Product',
      issueDetails: 'Screen stopped responding within two days.',
      requestedResolution: 'Replacement',
      responseDays: 5,
      letterDate: DateTime(2026, 12, 31),
    );

    expect(letter, contains('ORD-5566'));
    expect(letter, contains('GadgetStore'));
    expect(letter, contains('Smart Watch'));
    expect(letter, contains('\$129.00'));
    expect(letter, contains('Replacement'));
    expect(letter, contains('5 business days'));
    expect(letter, contains('Asha'));
  });

  testWidgets('Complaint letter screen generates preview on tap',
      (tester) async {
    final record = PurchaseRecord(
      id: '998877',
      itemName: 'Water Kettle',
      storeName: 'KitchenMart',
      category: 'Household',
      quantity: 1,
      unitPrice: 28.0,
      purchaseDate: DateTime(2026, 12, 20),
    );

    await tester.pumpWidget(
      MaterialApp(home: ComplaintLetterScreen(initialPurchase: record)),
    );

    expect(find.text('Customer Complaint Letter'), findsOneWidget);
    expect(find.text('Water Kettle'), findsOneWidget);

    await tester.ensureVisible(find.text('Generate complaint letter'));
    await tester.tap(find.text('Generate complaint letter'));
    await tester.pump();

    expect(find.text('Draft preview'), findsOneWidget);
    expect(find.text('Copy complaint letter'), findsOneWidget);
  });

  testWidgets('Consumer laws screen renders core protection topics',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ConsumerLawsScreen()),
    );

    expect(find.text('Consumer Protection Laws'), findsOneWidget);
    expect(find.text('Core Consumer Protection Statutes'), findsOneWidget);
    expect(find.text('Product Liability Rules'), findsOneWidget);
    expect(find.text('E-Commerce & Distance Selling'), findsOneWidget);
  });

  test('WarrantyRecord tracks elapsed warranty period progress', () {
    final warranty = WarrantyRecord(
      id: '900010',
      itemName: 'Refrigerator',
      storeName: 'CoolAppliances',
      purchaseDate: DateTime(2026, 1, 1),
      durationMonths: 12,
    );

    expect(warranty.elapsedProgress(referenceDate: DateTime(2026, 1, 1)), 0.0);
    expect(
      warranty.elapsedProgress(referenceDate: DateTime(2026, 7, 2)),
      closeTo(0.5, 0.02),
    );
    expect(warranty.elapsedProgress(referenceDate: DateTime(2027, 6, 1)), 1.0);
  });

  testWidgets('Payment confirmation screen renders code and status',
      (tester) async {
    final payment = PaymentDetail(
      id: '99112233',
      itemName: 'Bluetooth Headphones',
      method: 'UPI',
      provider: 'GPay',
      maskedReference: '**** 2211',
      transactionId: 'UTR-778899',
      amount: 79.5,
      paymentDate: DateTime(2026, 12, 31),
      status: 'Paid',
    );

    expect(payment.confirmationCode, 'CNF-20261231-112233');
    expect(payment.isConfirmed, isTrue);
    expect(
      payment.buildConfirmationText(),
      contains('BUYLOG PAYMENT CONFIRMED'),
    );

    await tester.pumpWidget(
      MaterialApp(home: PaymentConfirmationScreen(payment: payment)),
    );

    expect(find.text('PAYMENT CONFIRMED'), findsOneWidget);
    expect(find.text('CNF-20261231-112233'), findsWidgets);
    expect(find.text('\$79.50'), findsOneWidget);
    expect(find.text('UTR-778899'), findsOneWidget);
  });

  test('ExpenseReportBuilder filters periods, builds CSV and text report', () {
    final records = <PurchaseRecord>[
      PurchaseRecord(
        id: '1',
        itemName: 'Rice, Basmati',
        storeName: 'FreshMart',
        category: 'Groceries',
        quantity: 2,
        unitPrice: 10.0,
        purchaseDate: DateTime(2026, 12, 20),
      ),
      PurchaseRecord(
        id: '2',
        itemName: 'Headset',
        storeName: 'AudioHub',
        category: 'Electronics',
        quantity: 1,
        unitPrice: 60.0,
        purchaseDate: DateTime(2026, 10, 5),
        isOnline: true,
        orderId: 'AH-101',
      ),
    ];

    final thisMonth = ExpenseReportBuilder.filterRecords(
      records,
      period: ExpensePeriod.thisMonth,
      referenceDate: DateTime(2026, 12, 31),
    );
    expect(thisMonth.length, 1);
    expect(thisMonth.single.itemName, 'Rice, Basmati');

    final csv = ExpenseReportBuilder.buildCsv(records);
    expect(csv, contains('"Rice, Basmati"'));
    expect(csv, contains('AH-101'));

    final report = ExpenseReportBuilder.buildReportText(
      records,
      period: ExpensePeriod.allTime,
      refundedAmount: 10.0,
      generatedAt: DateTime(2026, 12, 31),
    );
    expect(report, contains('BUYLOG EXPENSE REPORT'));
    expect(report, contains('Gross Spend: \$80.00'));
    expect(report, contains('Net Expense: \$70.00'));
  });

  testWidgets('Expense report screen displays totals and export actions',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    await controller.addRecord(
      PurchaseRecord(
        id: '51',
        itemName: 'Desk Lamp',
        storeName: 'LightCo',
        category: 'Household',
        quantity: 1,
        unitPrice: 35.0,
        purchaseDate: DateTime(2026, 12, 25),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: ExpenseReportScreen(controller: controller)),
    );

    expect(find.text('Shopping Expense Report'), findsOneWidget);
    expect(find.text('View report'), findsOneWidget);
    expect(find.text('Export CSV'), findsOneWidget);
    expect(find.text('Expense by category'), findsOneWidget);
  });

  testWidgets('Category receipts screen groups receipts with spend shares',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    await controller.addRecord(
      PurchaseRecord(
        id: '61',
        itemName: 'Multivitamins',
        storeName: 'CarePharmacy',
        category: 'Health',
        quantity: 1,
        unitPrice: 20.0,
        purchaseDate: DateTime(2026, 12, 22),
      ),
    );
    await controller.addRecord(
      PurchaseRecord(
        id: '62',
        itemName: 'Metro Card',
        storeName: 'CityRail',
        category: 'Transport',
        quantity: 1,
        unitPrice: 30.0,
        purchaseDate: DateTime(2026, 12, 24),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: CategoryReceiptsScreen(controller: controller)),
    );

    expect(find.text('Receipts by Category'), findsOneWidget);
    expect(find.text('2 active categories'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);
    expect(find.text('1 receipt • 60% of total'), findsOneWidget);
  });

  test('DefectiveRightsChecker evaluates safety hazards and escalations', () {
    final safety = DefectiveRightsChecker.evaluate(
      defectType: DefectType.safetyHazard,
      daysSincePurchase: 45,
      hasReceipt: true,
      inWarranty: true,
      isOnline: true,
      sellerRefused: true,
    );
    expect(safety.claimStrength, 'Strong');
    expect(safety.remedies.first.priority, 'Urgent');
    expect(safety.headline, 'Escalation options available');

    final weak = DefectiveRightsChecker.evaluate(
      defectType: DefectType.manufacturingDefect,
      daysSincePurchase: 200,
      hasReceipt: false,
      inWarranty: false,
      isOnline: false,
      sellerRefused: false,
    );
    expect(weak.claimStrength, 'Needs Evidence');
  });

  testWidgets('Defective product rights screen shows assessment',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DefectiveRightsScreen()),
    );

    expect(find.text('Defective Product Rights'), findsOneWidget);
    expect(find.text('CLAIM STRENGTH: STRONG'), findsOneWidget);
    expect(find.text('Applicable rights & remedies'), findsOneWidget);
  });

  test('ExchangeRequestBuilder generates formatted exchange slip', () {
    final purchase = PurchaseRecord(
      id: '881122',
      itemName: 'Cotton Shirt (M)',
      storeName: 'StyleBay',
      category: 'Clothing',
      quantity: 1,
      unitPrice: 32.0,
      purchaseDate: DateTime(2026, 12, 18),
      isOnline: true,
      orderId: 'SB-445566',
    );

    final slip = ExchangeRequestBuilder.buildFromPurchase(
      purchase,
      customerName: 'Riya',
      requestedReplacement: 'Cotton Shirt (L)',
      reason: 'Wrong Size / Fit',
      requestDate: DateTime(2026, 12, 31),
    );

    expect(slip, contains('EX-20261231-445566'));
    expect(slip, contains('StyleBay'));
    expect(slip, contains('Cotton Shirt (L)'));
    expect(slip, contains('Wrong Size / Fit'));
    expect(slip, contains('Riya'));
  });

  testWidgets('Exchange request screen generates preview', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExchangeRequestScreen()),
    );

    expect(find.text('Product Exchange Request'), findsOneWidget);
    await tester.ensureVisible(find.text('Generate exchange request'));
    await tester.tap(find.text('Generate exchange request'));
    await tester.pump();

    expect(find.text('Request preview'), findsOneWidget);
    expect(find.text('Copy exchange request'), findsOneWidget);
  });

  test('LostReceiptDeclarationBuilder formats declaration statement', () {
    final purchase = PurchaseRecord(
      id: '774411',
      itemName: 'Microwave Oven',
      storeName: 'ElectroHub',
      category: 'Household',
      quantity: 1,
      unitPrice: 110.0,
      purchaseDate: DateTime(2026, 12, 5),
      isOnline: true,
      orderId: 'EH-998877',
    );

    final text = LostReceiptDeclarationBuilder.buildFromPurchase(
      purchase,
      declarantName: 'Kiran',
      contactInfo: 'kiran@example.com',
      alternateProof: 'UPI / Digital Wallet Reference',
      purpose: 'Warranty Service Claim',
      declarationDate: DateTime(2026, 12, 31),
    );

    expect(text, contains('LRD-20261231-998877'));
    expect(text, contains('ElectroHub'));
    expect(text, contains('Microwave Oven'));
    expect(text, contains('\$110.00'));
    expect(text, contains('Warranty Service Claim'));
    expect(text, contains('Kiran'));
  });

  testWidgets('Lost receipt screen generates declaration preview',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LostReceiptScreen()),
    );

    expect(find.text('Lost Receipt Declaration'), findsOneWidget);
    await tester.ensureVisible(find.text('Generate declaration'));
    await tester.tap(find.text('Generate declaration'));
    await tester.pump();

    expect(find.text('Declaration preview'), findsOneWidget);
    expect(find.text('Copy declaration'), findsOneWidget);
  });

  test('OrderTracker computes stages, progress, and filters', () {
    final orders = <PurchaseRecord>[
      PurchaseRecord(
        id: '1',
        itemName: 'Laptop Bag',
        storeName: 'BagCo',
        category: 'Other',
        quantity: 1,
        unitPrice: 40.0,
        purchaseDate: DateTime(2026, 12, 28),
        isOnline: true,
        platform: 'Amazon',
        orderId: 'AMZ-111',
        trackingStatus: 'Shipped',
      ),
      PurchaseRecord(
        id: '2',
        itemName: 'Phone Case',
        storeName: 'CaseShop',
        category: 'Electronics',
        quantity: 1,
        unitPrice: 15.0,
        purchaseDate: DateTime(2026, 12, 20),
        isOnline: true,
        platform: 'Flipkart',
        orderId: 'FK-222',
        trackingStatus: 'Delivered',
      ),
      PurchaseRecord(
        id: '3',
        itemName: 'Milk',
        storeName: 'Corner Store',
        category: 'Groceries',
        quantity: 1,
        unitPrice: 3.0,
        purchaseDate: DateTime(2026, 12, 30),
        isOnline: false,
      ),
    ];

    expect(OrderTracker.nextStage('Shipped'), 'Out for Delivery');
    expect(OrderTracker.nextStage('Delivered'), isNull);
    expect(OrderTracker.progressForStatus('Shipped'), 0.5);
    expect(OrderTracker.pendingCount(orders), 1);

    final pending = OrderTracker.filterOrders(orders, statusFilter: 'Pending');
    expect(pending.length, 1);
    expect(pending.single.orderId, 'AMZ-111');
  });

  testWidgets('Delivery tracker screen advances order status', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    await controller.addRecord(
      PurchaseRecord(
        id: '100',
        itemName: 'Tablet Stand',
        storeName: 'DeskGear',
        category: 'Electronics',
        quantity: 1,
        unitPrice: 24.0,
        purchaseDate: DateTime(2026, 12, 29),
        isOnline: true,
        platform: 'Amazon',
        orderId: 'ORD-500',
        trackingStatus: 'Ordered',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: DeliveryTrackerScreen(controller: controller)),
    );

    expect(find.text('Delivery & Order Tracker'), findsOneWidget);
    expect(find.text('Order ID: ORD-500'), findsOneWidget);
    expect(find.text('Mark Shipped'), findsOneWidget);

    await tester.tap(find.text('Mark Shipped'));
    await tester.pumpAndSettle();

    expect(controller.onlineRecords.single.trackingStatus, 'Shipped');
    expect(find.text('Mark Out for Delivery'), findsOneWidget);
  });

  test('DigitalInvoice formats plain text, markdown, and JSON accurately', () {
    final record = PurchaseRecord(
      id: '551122',
      itemName: 'Wireless Mouse',
      storeName: 'TechWorld',
      category: 'Electronics',
      quantity: 2,
      unitPrice: 25.0,
      purchaseDate: DateTime(2026, 12, 31),
      orderId: 'TW-900',
    );

    final invoice = DigitalInvoiceFormatter.fromPurchase(
      record,
      buyerName: 'Meera',
      taxRatePercent: 10,
      discountAmount: 5.0,
    );

    expect(invoice.invoiceNumber, 'INV-20261231-551122');
    expect(invoice.subtotal, 50.0);
    expect(invoice.taxableAmount, 45.0);
    expect(invoice.taxAmount, 4.5);
    expect(invoice.grandTotal, 49.5);
    expect(invoice.toPlainText(), contains('DIGITAL TAX INVOICE'));
    expect(invoice.toMarkdown(), contains('| Wireless Mouse | 2 |'));
    expect(invoice.toJsonString(), contains('"buylog.digital_invoice.v1"'));
  });

  testWidgets('Digital invoice screen switches output formats', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DigitalInvoiceScreen()),
    );

    expect(find.text('Digital Invoice Format'), findsOneWidget);
    expect(find.text('Plain Text'), findsOneWidget);
    expect(find.text('Markdown'), findsOneWidget);
    expect(find.text('JSON'), findsOneWidget);
  });

  test('CompleteReportBuilder combines purchases, warranties, returns, payments',
      () {
    final purchase = PurchaseRecord(
      id: 'p1',
      itemName: 'Laptop',
      storeName: 'CompWorld',
      category: 'Electronics',
      quantity: 1,
      unitPrice: 1000.0,
      purchaseDate: DateTime(2026, 12, 10),
      isOnline: true,
      orderId: 'CW-10',
    );
    final warranty = WarrantyRecord(
      id: 'w1',
      purchaseId: 'p1',
      itemName: 'Laptop',
      storeName: 'CompWorld',
      purchaseDate: DateTime(2026, 12, 10),
      durationMonths: 12,
    );
    final returnRec = ReturnRecord(
      id: 'r1',
      purchaseId: 'p1',
      itemName: 'Laptop Sleeve',
      storeName: 'CompWorld',
      returnDate: DateTime(2026, 12, 20),
      reason: 'Size / Fit Issue',
      refundMethod: 'Original Payment Method',
      refundAmount: 50.0,
      status: 'Refunded',
    );
    final payment = PaymentDetail(
      id: 'pay1',
      purchaseId: 'p1',
      itemName: 'Laptop',
      method: 'UPI',
      amount: 1000.0,
      paymentDate: DateTime(2026, 12, 10),
      status: 'Paid',
    );

    final report = CompleteReportBuilder.build(
      purchases: <PurchaseRecord>[purchase],
      warranties: <WarrantyRecord>[warranty],
      returns: <ReturnRecord>[returnRec],
      payments: <PaymentDetail>[payment],
      generatedAt: DateTime(2026, 12, 31),
    );

    expect(report.reportCode, 'FULL-20261231-001');
    expect(report.summary.totalSpent, 1000.0);
    expect(report.totalRefunded, 50.0);
    expect(report.netSpend, 950.0);
    expect(report.activeWarranties, 1);
    expect(report.totalPaidLogged, 1000.0);
    expect(report.toPlainText(), contains('BUYLOG COMPLETE PURCHASE RECORD REPORT'));
    expect(report.toMarkdown(), contains('# BuyLog Complete Purchase Record Report'));
    expect(report.toJsonString(), contains('"buylog.complete_report.v1"'));
  });

  testWidgets('Complete report screen renders module counts and copy button',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final controller = PurchaseBookController();
    await controller.addRecord(
      PurchaseRecord(
        id: 'p9',
        itemName: 'Office Desk',
        storeName: 'FurniCo',
        category: 'Household',
        quantity: 1,
        unitPrice: 250.0,
        purchaseDate: DateTime(2026, 12, 28),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CompleteReportScreen(purchaseController: controller),
      ),
    );

    expect(find.text('Complete Purchase Report'), findsOneWidget);
    expect(find.text('Net Spend: \$250.00'), findsOneWidget);
    expect(find.text('Copy complete report'), findsOneWidget);
  });
}
