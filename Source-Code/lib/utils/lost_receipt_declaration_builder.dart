import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

class LostReceiptDeclarationBuilder {
  const LostReceiptDeclarationBuilder._();

  static const List<String> purposes = <String>[
    'Return / Refund Claim',
    'Warranty Service Claim',
    'Expense Reimbursement',
    'Tax / Audit Record',
    'Insurance Claim',
    'Other',
  ];

  static const List<String> alternateProofs = <String>[
    'Bank / Card Statement',
    'UPI / Digital Wallet Reference',
    'Email / SMS Confirmation',
    'Store Loyalty Account',
    'Order History Screenshot',
    'None Available',
  ];

  static String declarationCode(String reference, DateTime date) {
    final compactDate = ReceiptFormatter.formatDate(date).replaceAll('-', '');
    final cleaned = reference.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = cleaned.length > 6
        ? cleaned.substring(cleaned.length - 6)
        : cleaned.padLeft(6, '0');
    return 'LRD-$compactDate-${suffix.toUpperCase()}';
  }

  static String build({
    required String declarantName,
    required String contactInfo,
    required String sellerName,
    required String itemName,
    required DateTime purchaseDate,
    required double amountPaid,
    required String paymentMethod,
    required String alternateProof,
    required String purpose,
    String lossCircumstance = '',
    String paymentReference = '',
    DateTime? declarationDate,
  }) {
    final effectiveDate = declarationDate ?? DateTime.now();
    final codeSeed = paymentReference.trim().isNotEmpty
        ? paymentReference.trim()
        : itemName;
    final code = declarationCode(codeSeed, effectiveDate);
    final safeName =
        declarantName.trim().isEmpty ? '[Your Full Name]' : declarantName.trim();
    final safeSeller =
        sellerName.trim().isEmpty ? '[Seller / Store Name]' : sellerName.trim();
    final safeItem =
        itemName.trim().isEmpty ? '[Purchased Item]' : itemName.trim();
    final safeCircumstance = lossCircumstance.trim().isEmpty
        ? 'The original paper or digital receipt was misplaced and cannot be located despite a thorough search.'
        : lossCircumstance.trim();

    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('  LOST RECEIPT DECLARATION')
      ..writeln('==============================')
      ..writeln('Declaration ID : $code')
      ..writeln('Date           : ${ReceiptFormatter.formatDate(effectiveDate)}')
      ..writeln('Declared By    : $safeName');

    if (contactInfo.trim().isNotEmpty) {
      buffer.writeln('Contact        : ${contactInfo.trim()}');
    }

    buffer
      ..writeln('------------------------------')
      ..writeln('PURCHASE DETAILS')
      ..writeln('Seller / Store : $safeSeller')
      ..writeln('Item           : $safeItem')
      ..writeln('Purchase Date  : ${ReceiptFormatter.formatDate(purchaseDate)}')
      ..writeln('Amount Paid    : ${ReceiptFormatter.formatCurrency(amountPaid)}')
      ..writeln('Payment Method : $paymentMethod');

    if (paymentReference.trim().isNotEmpty) {
      buffer.writeln('Payment Ref    : ${paymentReference.trim()}');
    }

    buffer
      ..writeln('Alternate Proof: $alternateProof')
      ..writeln('Purpose        : $purpose')
      ..writeln('------------------------------')
      ..writeln('STATEMENT')
      ..writeln(safeCircumstance)
      ..writeln()
      ..writeln(
        'I hereby declare that the details above are accurate to the best of my knowledge, that the original receipt has been lost or is unavailable, and that no duplicate claim has been submitted for this purchase.',
      )
      ..writeln()
      ..writeln('Signature: ____________________')
      ..write('Name: $safeName');

    return buffer.toString();
  }

  static String buildFromPurchase(
    PurchaseRecord record, {
    String declarantName = '',
    String contactInfo = '',
    String paymentMethod = 'Card / UPI',
    String alternateProof = 'Bank / Card Statement',
    String purpose = 'Warranty Service Claim',
    String lossCircumstance = '',
    DateTime? declarationDate,
  }) {
    final reference = record.isOnline && record.orderId.trim().isNotEmpty
        ? record.orderId.trim()
        : ReceiptFormatter.receiptNumber(record);

    return build(
      declarantName: declarantName,
      contactInfo: contactInfo,
      sellerName: record.storeName,
      itemName: record.itemName,
      purchaseDate: record.purchaseDate,
      amountPaid: record.totalAmount,
      paymentMethod: paymentMethod,
      alternateProof: alternateProof,
      purpose: purpose,
      lossCircumstance: lossCircumstance,
      paymentReference: reference,
      declarationDate: declarationDate,
    );
  }
}
