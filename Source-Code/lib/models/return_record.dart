import 'dart:convert';

import '../utils/receipt_formatter.dart';

class ReturnRecord {
  const ReturnRecord({
    required this.id,
    this.purchaseId = '',
    required this.itemName,
    required this.storeName,
    required this.returnDate,
    required this.reason,
    required this.refundMethod,
    required this.refundAmount,
    this.status = 'Requested',
    this.trackingNote = '',
    this.notes = '',
  });

  final String id;
  final String purchaseId;
  final String itemName;
  final String storeName;
  final DateTime returnDate;
  final String reason;
  final String refundMethod;
  final double refundAmount;
  final String status;
  final String trackingNote;
  final String notes;

  static const List<String> reasons = <String>[
    'Defective / Damaged',
    'Wrong Item Received',
    'Size / Fit Issue',
    'Not as Described',
    'Changed Mind',
    'Missing Parts',
    'Other',
  ];

  static const List<String> refundMethods = <String>[
    'Original Payment Method',
    'Store Credit',
    'Replacement / Exchange',
    'Cash',
    'Bank Transfer / UPI',
  ];

  static const List<String> statuses = <String>[
    'Requested',
    'Approved',
    'Shipped Back',
    'Refunded',
    'Exchanged',
    'Rejected',
  ];

  bool get isOpen =>
      status != 'Refunded' && status != 'Exchanged' && status != 'Rejected';

  bool get isRefunded => status == 'Refunded';

  String get returnCode {
    final compactDate =
        ReceiptFormatter.formatDate(returnDate).replaceAll('-', '');
    final cleanedId = id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = cleanedId.length > 6
        ? cleanedId.substring(cleanedId.length - 6)
        : cleanedId.padLeft(6, '0');
    return 'RT-$compactDate-${suffix.toUpperCase()}';
  }

  ReturnRecord copyWith({
    String? id,
    String? purchaseId,
    String? itemName,
    String? storeName,
    DateTime? returnDate,
    String? reason,
    String? refundMethod,
    double? refundAmount,
    String? status,
    String? trackingNote,
    String? notes,
  }) {
    return ReturnRecord(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      itemName: itemName ?? this.itemName,
      storeName: storeName ?? this.storeName,
      returnDate: returnDate ?? this.returnDate,
      reason: reason ?? this.reason,
      refundMethod: refundMethod ?? this.refundMethod,
      refundAmount: refundAmount ?? this.refundAmount,
      status: status ?? this.status,
      trackingNote: trackingNote ?? this.trackingNote,
      notes: notes ?? this.notes,
    );
  }

  String buildPlainText() {
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('    BUYLOG RETURN RECORD')
      ..writeln('==============================')
      ..writeln('Return ID   : $returnCode')
      ..writeln('Item        : $itemName')
      ..writeln('Seller      : $storeName')
      ..writeln('Return Date : ${ReceiptFormatter.formatDate(returnDate)}')
      ..writeln('Reason      : $reason')
      ..writeln('Method      : $refundMethod')
      ..writeln('Amount      : ${ReceiptFormatter.formatCurrency(refundAmount)}')
      ..writeln('Status      : $status');

    if (trackingNote.trim().isNotEmpty) {
      buffer.writeln('Tracking    : ${trackingNote.trim()}');
    }
    if (notes.trim().isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('Notes: ${notes.trim()}');
    }

    buffer
      ..writeln('==============================')
      ..write('Keep until your refund or exchange is completed.');
    return buffer.toString();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'purchaseId': purchaseId,
      'itemName': itemName,
      'storeName': storeName,
      'returnDate': returnDate.toIso8601String(),
      'reason': reason,
      'refundMethod': refundMethod,
      'refundAmount': refundAmount,
      'status': status,
      'trackingNote': trackingNote,
      'notes': notes,
    };
  }

  factory ReturnRecord.fromJson(Map<String, dynamic> json) {
    return ReturnRecord(
      id: json['id'] as String,
      purchaseId: (json['purchaseId'] as String?) ?? '',
      itemName: json['itemName'] as String,
      storeName: json['storeName'] as String,
      returnDate: DateTime.parse(json['returnDate'] as String),
      reason: json['reason'] as String,
      refundMethod: json['refundMethod'] as String,
      refundAmount: (json['refundAmount'] as num).toDouble(),
      status: (json['status'] as String?) ?? 'Requested',
      trackingNote: (json['trackingNote'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
    );
  }

  static String encodeList(List<ReturnRecord> records) {
    final payload = records.map((record) => record.toJson()).toList();
    return jsonEncode(payload);
  }

  static List<ReturnRecord> decodeList(String source) {
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .map((entry) => ReturnRecord.fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
