import 'dart:convert';

import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

class InvoiceLineItem {
  const InvoiceLineItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
  });

  final String description;
  final int quantity;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'description': description,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'lineTotal': double.parse(lineTotal.toStringAsFixed(2)),
    };
  }
}

class DigitalInvoice {
  const DigitalInvoice({
    required this.invoiceNumber,
    required this.issueDate,
    required this.sellerName,
    this.sellerContact = '',
    required this.buyerName,
    this.buyerContact = '',
    required this.items,
    this.taxRatePercent = 0,
    this.discountAmount = 0,
    this.paymentMethod = 'Unspecified',
    this.paymentStatus = 'Paid',
    this.orderReference = '',
    this.notes = '',
  });

  final String invoiceNumber;
  final DateTime issueDate;
  final String sellerName;
  final String sellerContact;
  final String buyerName;
  final String buyerContact;
  final List<InvoiceLineItem> items;
  final double taxRatePercent;
  final double discountAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String orderReference;
  final String notes;

  double get subtotal =>
      items.fold<double>(0, (sum, item) => sum + item.lineTotal);

  double get taxableAmount =>
      (subtotal - discountAmount).clamp(0.0, double.infinity);

  double get taxAmount => taxableAmount * (taxRatePercent / 100);

  double get grandTotal => taxableAmount + taxAmount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schema': 'buylog.digital_invoice.v1',
      'invoiceNumber': invoiceNumber,
      'issueDate': ReceiptFormatter.formatDate(issueDate),
      'seller': <String, String>{
        'name': sellerName,
        'contact': sellerContact,
      },
      'buyer': <String, String>{
        'name': buyerName,
        'contact': buyerContact,
      },
      'orderReference': orderReference,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': double.parse(subtotal.toStringAsFixed(2)),
      'discount': double.parse(discountAmount.toStringAsFixed(2)),
      'taxRatePercent': taxRatePercent,
      'taxAmount': double.parse(taxAmount.toStringAsFixed(2)),
      'grandTotal': double.parse(grandTotal.toStringAsFixed(2)),
      'notes': notes,
    };
  }

  String toJsonString() {
    return const JsonEncoder.withIndent('  ').convert(toJson());
  }

  String toMarkdown() {
    final buffer = StringBuffer()
      ..writeln('# Digital Invoice: $invoiceNumber')
      ..writeln()
      ..writeln('- **Issue Date:** ${ReceiptFormatter.formatDate(issueDate)}')
      ..writeln('- **Seller:** $sellerName${sellerContact.isNotEmpty ? ' ($sellerContact)' : ''}')
      ..writeln('- **Buyer:** $buyerName${buyerContact.isNotEmpty ? ' ($buyerContact)' : ''}')
      ..writeln('- **Payment:** $paymentMethod ($paymentStatus)');

    if (orderReference.trim().isNotEmpty) {
      buffer.writeln('- **Order Ref:** ${orderReference.trim()}');
    }

    buffer
      ..writeln()
      ..writeln('| Item | Qty | Unit Price | Total |')
      ..writeln('| --- | ---: | ---: | ---: |');

    for (final item in items) {
      buffer.writeln(
        '| ${item.description} | ${item.quantity} | ${ReceiptFormatter.formatCurrency(item.unitPrice)} | ${ReceiptFormatter.formatCurrency(item.lineTotal)} |',
      );
    }

    buffer
      ..writeln()
      ..writeln('- **Subtotal:** ${ReceiptFormatter.formatCurrency(subtotal)}')
      ..writeln('- **Discount:** -${ReceiptFormatter.formatCurrency(discountAmount)}')
      ..writeln('- **Tax (${taxRatePercent.toStringAsFixed(1)}%):** ${ReceiptFormatter.formatCurrency(taxAmount)}')
      ..write('- **Grand Total:** **${ReceiptFormatter.formatCurrency(grandTotal)}**');

    if (notes.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..writeln()
        ..write('> Notes: ${notes.trim()}');
    }

    return buffer.toString();
  }

  String toPlainText() {
    final buffer = StringBuffer()
      ..writeln('========================================')
      ..writeln('          DIGITAL TAX INVOICE')
      ..writeln('========================================')
      ..writeln('Invoice No : $invoiceNumber')
      ..writeln('Issue Date : ${ReceiptFormatter.formatDate(issueDate)}')
      ..writeln('Seller     : $sellerName');

    if (sellerContact.trim().isNotEmpty) {
      buffer.writeln('Seller ID  : ${sellerContact.trim()}');
    }
    buffer.writeln('Buyer      : $buyerName');
    if (buyerContact.trim().isNotEmpty) {
      buffer.writeln('Buyer Info : ${buyerContact.trim()}');
    }
    if (orderReference.trim().isNotEmpty) {
      buffer.writeln('Order Ref  : ${orderReference.trim()}');
    }
    buffer
      ..writeln('Payment    : $paymentMethod ($paymentStatus)')
      ..writeln('----------------------------------------')
      ..writeln('ITEMS');

    for (final item in items) {
      buffer.writeln(
        '- ${item.description} (${item.quantity} x ${ReceiptFormatter.formatCurrency(item.unitPrice)}) = ${ReceiptFormatter.formatCurrency(item.lineTotal)}',
      );
    }

    buffer
      ..writeln('----------------------------------------')
      ..writeln('Subtotal   : ${ReceiptFormatter.formatCurrency(subtotal)}')
      ..writeln('Discount   : -${ReceiptFormatter.formatCurrency(discountAmount)}')
      ..writeln(
        'Tax (${taxRatePercent.toStringAsFixed(1)}%) : ${ReceiptFormatter.formatCurrency(taxAmount)}',
      )
      ..writeln('GRAND TOTAL: ${ReceiptFormatter.formatCurrency(grandTotal)}')
      ..write('========================================');

    if (notes.trim().isNotEmpty) {
      buffer
        ..writeln()
        ..write('Notes: ${notes.trim()}');
    }

    return buffer.toString();
  }
}

class DigitalInvoiceFormatter {
  const DigitalInvoiceFormatter._();

  static String invoiceNumberFromId(String id, DateTime date) {
    final compactDate = ReceiptFormatter.formatDate(date).replaceAll('-', '');
    final cleaned = id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = cleaned.length > 6
        ? cleaned.substring(cleaned.length - 6)
        : cleaned.padLeft(6, '0');
    return 'INV-$compactDate-${suffix.toUpperCase()}';
  }

  static DigitalInvoice fromPurchase(
    PurchaseRecord record, {
    String sellerContact = '',
    String buyerName = 'Customer',
    String buyerContact = '',
    double taxRatePercent = 0,
    double discountAmount = 0,
    String paymentMethod = 'Digital Payment',
    String paymentStatus = 'Paid',
  }) {
    return DigitalInvoice(
      invoiceNumber: invoiceNumberFromId(record.id, record.purchaseDate),
      issueDate: record.purchaseDate,
      sellerName: record.storeName.trim().isEmpty
          ? 'Seller'
          : record.storeName.trim(),
      sellerContact: sellerContact,
      buyerName: buyerName.trim().isEmpty ? 'Customer' : buyerName.trim(),
      buyerContact: buyerContact,
      items: <InvoiceLineItem>[
        InvoiceLineItem(
          description: record.itemName,
          quantity: record.quantity,
          unitPrice: record.unitPrice,
        ),
      ],
      taxRatePercent: taxRatePercent,
      discountAmount: discountAmount,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      orderReference: record.orderId,
      notes: record.notes,
    );
  }
}
