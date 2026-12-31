import 'dart:convert';

import '../utils/receipt_formatter.dart';

enum WarrantyStatus { active, expiringSoon, expired }

class WarrantyRecord {
  const WarrantyRecord({
    required this.id,
    this.purchaseId = '',
    required this.itemName,
    required this.storeName,
    required this.purchaseDate,
    required this.durationMonths,
    this.serialNumber = '',
    this.providerName = '',
    this.termsNotes = '',
  });

  final String id;
  final String purchaseId;
  final String itemName;
  final String storeName;
  final DateTime purchaseDate;
  final int durationMonths;
  final String serialNumber;
  final String providerName;
  final String termsNotes;

  static const List<int> commonDurations = <int>[3, 6, 12, 24, 36, 60];

  DateTime get expiryDate {
    final totalMonths = (purchaseDate.year * 12) + (purchaseDate.month - 1) + durationMonths;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay =
        purchaseDate.day <= lastDayOfMonth ? purchaseDate.day : lastDayOfMonth;
    return DateTime(targetYear, targetMonth, targetDay);
  }

  int daysRemaining({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return expiry.difference(today).inDays;
  }

  int get totalDurationDays {
    final start = DateTime(purchaseDate.year, purchaseDate.month, purchaseDate.day);
    final end = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return end.difference(start).inDays;
  }

  double elapsedProgress({DateTime? referenceDate}) {
    final total = totalDurationDays;
    if (total <= 0) {
      return 1.0;
    }
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(purchaseDate.year, purchaseDate.month, purchaseDate.day);
    final elapsed = today.difference(start).inDays;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  WarrantyStatus status({DateTime? referenceDate}) {
    final remaining = daysRemaining(referenceDate: referenceDate);
    if (remaining < 0) {
      return WarrantyStatus.expired;
    }
    if (remaining <= 30) {
      return WarrantyStatus.expiringSoon;
    }
    return WarrantyStatus.active;
  }

  String statusLabel({DateTime? referenceDate}) {
    switch (status(referenceDate: referenceDate)) {
      case WarrantyStatus.active:
        return 'Active';
      case WarrantyStatus.expiringSoon:
        return 'Expiring Soon';
      case WarrantyStatus.expired:
        return 'Expired';
    }
  }

  String get warrantyCode {
    final compactDate =
        ReceiptFormatter.formatDate(purchaseDate).replaceAll('-', '');
    final cleanedId = id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = cleanedId.length > 6
        ? cleanedId.substring(cleanedId.length - 6)
        : cleanedId.padLeft(6, '0');
    return 'WR-$compactDate-${suffix.toUpperCase()}';
  }

  String buildPlainText({DateTime? referenceDate}) {
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('    BUYLOG WARRANTY RECORD')
      ..writeln('==============================')
      ..writeln('Warranty ID : $warrantyCode')
      ..writeln('Item        : $itemName')
      ..writeln('Seller      : $storeName')
      ..writeln('Purchase Dt : ${ReceiptFormatter.formatDate(purchaseDate)}')
      ..writeln('Duration    : $durationMonths months')
      ..writeln('Expiry Date : ${ReceiptFormatter.formatDate(expiryDate)}')
      ..writeln('Status      : ${statusLabel(referenceDate: referenceDate)}');

    if (providerName.trim().isNotEmpty) {
      buffer.writeln('Provider    : ${providerName.trim()}');
    }
    if (serialNumber.trim().isNotEmpty) {
      buffer.writeln('Serial No   : ${serialNumber.trim()}');
    }
    if (termsNotes.trim().isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('Coverage: ${termsNotes.trim()}');
    }

    buffer
      ..writeln('==============================')
      ..write('Retain with your purchase receipt for warranty claims.');
    return buffer.toString();
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'purchaseId': purchaseId,
      'itemName': itemName,
      'storeName': storeName,
      'purchaseDate': purchaseDate.toIso8601String(),
      'durationMonths': durationMonths,
      'serialNumber': serialNumber,
      'providerName': providerName,
      'termsNotes': termsNotes,
    };
  }

  factory WarrantyRecord.fromJson(Map<String, dynamic> json) {
    return WarrantyRecord(
      id: json['id'] as String,
      purchaseId: (json['purchaseId'] as String?) ?? '',
      itemName: json['itemName'] as String,
      storeName: json['storeName'] as String,
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      durationMonths: (json['durationMonths'] as num).toInt(),
      serialNumber: (json['serialNumber'] as String?) ?? '',
      providerName: (json['providerName'] as String?) ?? '',
      termsNotes: (json['termsNotes'] as String?) ?? '',
    );
  }

  static String encodeList(List<WarrantyRecord> records) {
    final payload = records.map((record) => record.toJson()).toList();
    return jsonEncode(payload);
  }

  static List<WarrantyRecord> decodeList(String source) {
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .map((entry) => WarrantyRecord.fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
