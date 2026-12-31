import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

class ComplaintLetterBuilder {
  const ComplaintLetterBuilder._();

  static const List<String> issueTypes = <String>[
    'Defective / Damaged Product',
    'Missing / Wrong Item',
    'Billing Discrepancy',
    'Delayed / Missing Delivery',
    'Refund Not Processed',
    'Warranty Claim Denied',
    'Other Issue',
  ];

  static const List<String> resolutions = <String>[
    'Full Refund',
    'Replacement',
    'Repair under Warranty',
    'Billing Correction',
    'Written Explanation',
  ];

  static String build({
    required String customerName,
    required String contactInfo,
    required String sellerName,
    required String itemName,
    required String referenceNumber,
    required DateTime purchaseDate,
    required double amountPaid,
    required String issueType,
    required String issueDetails,
    required String requestedResolution,
    int responseDays = 7,
    DateTime? letterDate,
  }) {
    final safeDate = ReceiptFormatter.formatDate(letterDate ?? DateTime.now());
    final safePurchaseDate = ReceiptFormatter.formatDate(purchaseDate);
    final safeCustomer =
        customerName.trim().isEmpty ? '[Your Name]' : customerName.trim();
    final safeSeller =
        sellerName.trim().isEmpty ? 'Customer Support Team' : sellerName.trim();
    final safeItem =
        itemName.trim().isEmpty ? '[Product / Service Name]' : itemName.trim();
    final safeRef = referenceNumber.trim().isEmpty
        ? '[Invoice / Order No]'
        : referenceNumber.trim();
    final safeDetails = issueDetails.trim().isEmpty
        ? 'The item did not meet the promised quality, condition, or billing terms.'
        : issueDetails.trim();

    final buffer = StringBuffer()
      ..writeln('Date: $safeDate')
      ..writeln()
      ..writeln('To,')
      ..writeln('Customer Service / Grievance Officer')
      ..writeln(safeSeller)
      ..writeln()
      ..writeln(
        'Subject: Formal Complaint – $issueType (Ref: $safeRef)',
      )
      ..writeln()
      ..writeln('Dear Sir/Madam,')
      ..writeln()
      ..writeln(
        'I am writing to formally raise a complaint regarding my purchase of "$safeItem" made on $safePurchaseDate for ${ReceiptFormatter.formatCurrency(amountPaid)} (Invoice/Order Ref: $safeRef).',
      )
      ..writeln()
      ..writeln('Issue Summary ($issueType):')
      ..writeln(safeDetails)
      ..writeln()
      ..writeln('Requested Resolution:')
      ..writeln(
        'In accordance with your store policy and applicable consumer protection rights, I kindly request a $requestedResolution. I have retained my purchase record and supporting documentation for verification.',
      )
      ..writeln()
      ..writeln(
        'Please review this matter and respond within $responseDays business days with confirmation of the next steps. If unresolved, I reserve the right to escalate this complaint through the appropriate consumer grievance channel.',
      )
      ..writeln()
      ..writeln('Sincerely,')
      ..write(safeCustomer);

    if (contactInfo.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..write('Contact: ${contactInfo.trim()}');
    }

    return buffer.toString();
  }

  static String buildFromPurchase(
    PurchaseRecord record, {
    String customerName = '',
    String contactInfo = '',
    String issueType = 'Defective / Damaged Product',
    String issueDetails = '',
    String requestedResolution = 'Full Refund',
    int responseDays = 7,
    DateTime? letterDate,
  }) {
    final reference = record.isOnline && record.orderId.trim().isNotEmpty
        ? record.orderId.trim()
        : ReceiptFormatter.receiptNumber(record);

    return build(
      customerName: customerName,
      contactInfo: contactInfo,
      sellerName: record.storeName,
      itemName: record.itemName,
      referenceNumber: reference,
      purchaseDate: record.purchaseDate,
      amountPaid: record.totalAmount,
      issueType: issueType,
      issueDetails: issueDetails,
      requestedResolution: requestedResolution,
      responseDays: responseDays,
      letterDate: letterDate,
    );
  }
}
