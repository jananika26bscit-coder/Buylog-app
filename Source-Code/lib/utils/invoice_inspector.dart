import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

class InvoiceDetailField {
  const InvoiceDetailField({
    required this.label,
    required this.value,
    required this.isComplete,
    this.hint = '',
  });

  final String label;
  final String value;
  final bool isComplete;
  final String hint;
}

class InvoiceInspectionReport {
  const InvoiceInspectionReport({
    required this.invoiceNumber,
    required this.fields,
    required this.subtotal,
    required this.expectedTotal,
    required this.mathMatches,
    required this.hasWarrantyLink,
    required this.hasReturnLink,
    required this.hasPaymentLink,
  });

  final String invoiceNumber;
  final List<InvoiceDetailField> fields;
  final double subtotal;
  final double expectedTotal;
  final bool mathMatches;
  final bool hasWarrantyLink;
  final bool hasReturnLink;
  final bool hasPaymentLink;

  int get completedCount => fields.where((f) => f.isComplete).length;

  int get missingCount => fields.length - completedCount;

  int get completenessPercent {
    if (fields.isEmpty) {
      return 0;
    }
    return ((completedCount / fields.length) * 100).round().clamp(0, 100);
  }

  String get readinessLabel {
    if (completenessPercent == 100 && mathMatches) {
      return 'Complete';
    }
    if (completenessPercent >= 75 && mathMatches) {
      return 'Good';
    }
    return 'Incomplete';
  }

  String buildPlainText() {
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('  BUYLOG INVOICE INSPECTION')
      ..writeln('==============================')
      ..writeln('Invoice No   : $invoiceNumber')
      ..writeln('Readiness    : $readinessLabel ($completenessPercent%)')
      ..writeln('Completed    : $completedCount / ${fields.length} fields')
      ..writeln('Math Match   : ${mathMatches ? 'Verified' : 'Mismatch'}')
      ..writeln('------------------------------');

    for (final field in fields) {
      final mark = field.isComplete ? '[OK]' : '[--]';
      buffer.writeln('$mark ${field.label}: ${field.value}');
    }

    buffer
      ..writeln('------------------------------')
      ..writeln('Linked Warranty : ${hasWarrantyLink ? 'Yes' : 'No'}')
      ..writeln('Linked Return   : ${hasReturnLink ? 'Yes' : 'No'}')
      ..writeln('Linked Payment  : ${hasPaymentLink ? 'Yes' : 'No'}')
      ..write('==============================');
    return buffer.toString();
  }
}

class InvoiceInspector {
  const InvoiceInspector._();

  static InvoiceInspectionReport inspect(
    PurchaseRecord record, {
    bool hasWarrantyLink = false,
    bool hasReturnLink = false,
    bool hasPaymentLink = false,
  }) {
    final invoiceNo = ReceiptFormatter.receiptNumber(record);
    final subtotal = record.quantity * record.unitPrice;
    final mathMatches = (record.totalAmount - subtotal).abs() <= 0.001;

    final fields = <InvoiceDetailField>[
      InvoiceDetailField(
        label: 'Invoice Number',
        value: invoiceNo,
        isComplete: invoiceNo.isNotEmpty,
      ),
      InvoiceDetailField(
        label: 'Item Description',
        value: record.itemName.trim().isEmpty ? 'Missing' : record.itemName.trim(),
        isComplete: record.itemName.trim().isNotEmpty,
        hint: 'Add a clear product name for warranty or return claims.',
      ),
      InvoiceDetailField(
        label: 'Seller / Store',
        value: record.storeName.trim().isEmpty ? 'Missing' : record.storeName.trim(),
        isComplete: record.storeName.trim().isNotEmpty,
        hint: 'Seller identity is required on valid invoices.',
      ),
      InvoiceDetailField(
        label: 'Category',
        value: record.category.trim().isEmpty ? 'Missing' : record.category.trim(),
        isComplete: record.category.trim().isNotEmpty,
      ),
      InvoiceDetailField(
        label: 'Purchase Date',
        value: ReceiptFormatter.formatDate(record.purchaseDate),
        isComplete: true,
      ),
      InvoiceDetailField(
        label: 'Quantity & Unit Price',
        value:
            '${record.quantity} × ${ReceiptFormatter.formatCurrency(record.unitPrice)}',
        isComplete: record.quantity > 0 && record.unitPrice > 0,
        hint: 'Confirm unit price and quantity match the printed bill.',
      ),
      InvoiceDetailField(
        label: 'Line Total',
        value: ReceiptFormatter.formatCurrency(record.totalAmount),
        isComplete: mathMatches && record.totalAmount >= 0,
      ),
      InvoiceDetailField(
        label: 'Purchase Channel',
        value: record.isOnline ? 'Online' : 'In-store',
        isComplete: true,
      ),
      if (record.isOnline) ...[
        InvoiceDetailField(
          label: 'Platform',
          value: record.platform.trim().isEmpty ? 'Not recorded' : record.platform.trim(),
          isComplete: record.platform.trim().isNotEmpty,
          hint: 'Add the marketplace or site name for online dispute tracking.',
        ),
        InvoiceDetailField(
          label: 'Order ID',
          value: record.orderId.trim().isEmpty ? 'Not recorded' : record.orderId.trim(),
          isComplete: record.orderId.trim().isNotEmpty,
          hint: 'Record the order ID to verify online invoices quickly.',
        ),
        InvoiceDetailField(
          label: 'Delivery Status',
          value: record.trackingStatus,
          isComplete: record.trackingStatus.trim().isNotEmpty,
        ),
      ],
      InvoiceDetailField(
        label: 'Remarks / Notes',
        value: record.notes.trim().isEmpty ? 'Not recorded' : record.notes.trim(),
        isComplete: record.notes.trim().isNotEmpty,
        hint: 'Optional: store receipt reference, warranty terms, or return notes.',
      ),
    ];

    return InvoiceInspectionReport(
      invoiceNumber: invoiceNo,
      fields: List<InvoiceDetailField>.unmodifiable(fields),
      subtotal: subtotal,
      expectedTotal: subtotal,
      mathMatches: mathMatches,
      hasWarrantyLink: hasWarrantyLink,
      hasReturnLink: hasReturnLink,
      hasPaymentLink: hasPaymentLink,
    );
  }
}
