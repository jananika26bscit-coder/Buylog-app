import 'dart:convert';

import '../utils/receipt_formatter.dart';

class PaymentDetail {
  const PaymentDetail({
    required this.id,
    this.purchaseId = '',
    required this.itemName,
    required this.method,
    this.provider = '',
    this.maskedReference = '',
    this.transactionId = '',
    required this.amount,
    required this.paymentDate,
    this.status = 'Paid',
    this.notes = '',
  });

  final String id;
  final String purchaseId;
  final String itemName;
  final String method;
  final String provider;
  final String maskedReference;
  final String transactionId;
  final double amount;
  final DateTime paymentDate;
  final String status;
  final String notes;

  static const List<String> methods = <String>[
    'UPI',
    'Credit Card',
    'Debit Card',
    'Net Banking',
    'Digital Wallet',
    'Cash',
    'Other',
  ];

  static const List<String> statuses = <String>[
    'Paid',
    'Pending',
    'Refunded',
    'Failed',
  ];

  String get paymentCode {
    final compactDate =
        ReceiptFormatter.formatDate(paymentDate).replaceAll('-', '');
    final cleanedId = id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = cleanedId.length > 6
        ? cleanedId.substring(cleanedId.length - 6)
        : cleanedId.padLeft(6, '0');
    return 'PM-$compactDate-${suffix.toUpperCase()}';
  }

  String get confirmationCode => paymentCode.replaceFirst('PM-', 'CNF-');

  bool get isConfirmed => status == 'Paid';

  String get confirmationHeading {
    switch (status) {
      case 'Paid':
        return 'PAYMENT CONFIRMED';
      case 'Pending':
        return 'PAYMENT PENDING';
      case 'Refunded':
        return 'PAYMENT REFUNDED';
      case 'Failed':
        return 'PAYMENT FAILED';
      default:
        return 'PAYMENT STATUS';
    }
  }

  String buildConfirmationText() {
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('   BUYLOG $confirmationHeading')
      ..writeln('==============================')
      ..writeln('Confirm No  : $confirmationCode')
      ..writeln('Payment ID  : $paymentCode')
      ..writeln('Status      : $status')
      ..writeln('Amount      : ${ReceiptFormatter.formatCurrency(amount)}')
      ..writeln('Date        : ${ReceiptFormatter.formatDate(paymentDate)}')
      ..writeln('Item        : $itemName')
      ..writeln('Method      : $method');

    if (provider.trim().isNotEmpty) {
      buffer.writeln('Provider    : ${provider.trim()}');
    }
    if (maskedReference.trim().isNotEmpty) {
      buffer.writeln('Reference   : ${maskedReference.trim()}');
    }
    if (transactionId.trim().isNotEmpty) {
      buffer.writeln('Txn / UTR   : ${transactionId.trim()}');
    }
    if (notes.trim().isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('Notes: ${notes.trim()}');
    }

    buffer
      ..writeln('==============================')
      ..write('Self-logged confirmation for personal purchase tracking.');
    return buffer.toString();
  }

  String buildPlainText() {
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('    BUYLOG PAYMENT RECORD')
      ..writeln('==============================')
      ..writeln('Payment ID  : $paymentCode')
      ..writeln('Item        : $itemName')
      ..writeln('Method      : $method');

    if (provider.trim().isNotEmpty) {
      buffer.writeln('Provider    : ${provider.trim()}');
    }
    if (maskedReference.trim().isNotEmpty) {
      buffer.writeln('Reference   : ${maskedReference.trim()}');
    }
    if (transactionId.trim().isNotEmpty) {
      buffer.writeln('Txn / UTR   : ${transactionId.trim()}');
    }

    buffer
      ..writeln('Amount      : ${ReceiptFormatter.formatCurrency(amount)}')
      ..writeln('Date        : ${ReceiptFormatter.formatDate(paymentDate)}')
      ..writeln('Status      : $status');

    if (notes.trim().isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('Notes: ${notes.trim()}');
    }

    buffer
      ..writeln('==============================')
      ..write('Masked reference only — no sensitive card credentials stored.');
    return buffer.toString();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'purchaseId': purchaseId,
      'itemName': itemName,
      'method': method,
      'provider': provider,
      'maskedReference': maskedReference,
      'transactionId': transactionId,
      'amount': amount,
      'paymentDate': paymentDate.toIso8601String(),
      'status': status,
      'notes': notes,
    };
  }

  factory PaymentDetail.fromJson(Map<String, dynamic> json) {
    return PaymentDetail(
      id: json['id'] as String,
      purchaseId: (json['purchaseId'] as String?) ?? '',
      itemName: json['itemName'] as String,
      method: json['method'] as String,
      provider: (json['provider'] as String?) ?? '',
      maskedReference: (json['maskedReference'] as String?) ?? '',
      transactionId: (json['transactionId'] as String?) ?? '',
      amount: (json['amount'] as num).toDouble(),
      paymentDate: DateTime.parse(json['paymentDate'] as String),
      status: (json['status'] as String?) ?? 'Paid',
      notes: (json['notes'] as String?) ?? '',
    );
  }

  static String encodeList(List<PaymentDetail> records) {
    final payload = records.map((record) => record.toJson()).toList();
    return jsonEncode(payload);
  }

  static List<PaymentDetail> decodeList(String source) {
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .map((entry) => PaymentDetail.fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
