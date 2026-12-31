import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

class ExchangeRequestBuilder {
  const ExchangeRequestBuilder._();

  static const List<String> reasons = <String>[
    'Wrong Size / Fit',
    'Defective / Damaged',
    'Wrong Color / Variant',
    'Received Wrong Item',
    'Missing Accessories',
    'Other',
  ];

  static const List<String> exchangeMethods = <String>[
    'Doorstep Pickup & Swap',
    'In-Store Counter Exchange',
    'Courier Drop-Off',
  ];

  static String requestCode(String reference, DateTime date) {
    final compactDate = ReceiptFormatter.formatDate(date).replaceAll('-', '');
    final cleaned = reference.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = cleaned.length > 6
        ? cleaned.substring(cleaned.length - 6)
        : cleaned.padLeft(6, '0');
    return 'EX-$compactDate-${suffix.toUpperCase()}';
  }

  static String build({
    required String customerName,
    required String contactInfo,
    required String sellerName,
    required String originalItem,
    required String requestedReplacement,
    required String invoiceReference,
    required DateTime purchaseDate,
    required double amountPaid,
    required String reason,
    required String method,
    String notes = '',
    DateTime? requestDate,
  }) {
    final effectiveDate = requestDate ?? DateTime.now();
    final code = requestCode(
      invoiceReference.trim().isEmpty ? originalItem : invoiceReference,
      effectiveDate,
    );
    final safeCustomer =
        customerName.trim().isEmpty ? '[Your Name]' : customerName.trim();
    final safeSeller =
        sellerName.trim().isEmpty ? 'Customer Support Team' : sellerName.trim();
    final safeReplacement = requestedReplacement.trim().isEmpty
        ? 'Same product (defect-free replacement)'
        : requestedReplacement.trim();
    final safeRef = invoiceReference.trim().isEmpty
        ? '[Invoice / Order No]'
        : invoiceReference.trim();

    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('  BUYLOG EXCHANGE REQUEST')
      ..writeln('==============================')
      ..writeln('Request ID  : $code')
      ..writeln('Date        : ${ReceiptFormatter.formatDate(effectiveDate)}')
      ..writeln('To          : $safeSeller')
      ..writeln('Invoice Ref : $safeRef')
      ..writeln('Purchase Dt : ${ReceiptFormatter.formatDate(purchaseDate)}')
      ..writeln('Amount Paid : ${ReceiptFormatter.formatCurrency(amountPaid)}')
      ..writeln('------------------------------')
      ..writeln('Original Item : $originalItem')
      ..writeln('Replacement   : $safeReplacement')
      ..writeln('Reason        : $reason')
      ..writeln('Method        : $method');

    if (notes.trim().isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('Details: ${notes.trim()}');
    }

    buffer
      ..writeln('------------------------------')
      ..writeln(
        'Please confirm stock availability and exchange scheduling under your return/exchange policy.',
      )
      ..writeln()
      ..writeln('Requested by: $safeCustomer');

    if (contactInfo.trim().isNotEmpty) {
      buffer.write('Contact: ${contactInfo.trim()}');
    }

    return buffer.toString();
  }

  static String buildFromPurchase(
    PurchaseRecord record, {
    String customerName = '',
    String contactInfo = '',
    String requestedReplacement = '',
    String reason = 'Wrong Size / Fit',
    String method = 'Doorstep Pickup & Swap',
    String notes = '',
    DateTime? requestDate,
  }) {
    final reference = record.isOnline && record.orderId.trim().isNotEmpty
        ? record.orderId.trim()
        : ReceiptFormatter.receiptNumber(record);

    return build(
      customerName: customerName,
      contactInfo: contactInfo,
      sellerName: record.storeName,
      originalItem: record.itemName,
      requestedReplacement: requestedReplacement,
      invoiceReference: reference,
      purchaseDate: record.purchaseDate,
      amountPaid: record.totalAmount,
      reason: reason,
      method: method,
      notes: notes,
      requestDate: requestDate,
    );
  }
}
