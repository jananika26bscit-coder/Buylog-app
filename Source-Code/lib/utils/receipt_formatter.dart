import '../models/purchase_record.dart';

class ReceiptFormatter {
  const ReceiptFormatter._();

  static String formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  static String receiptNumber(PurchaseRecord record) {
    final compactDate = formatDate(record.purchaseDate).replaceAll('-', '');
    final cleanedId = record.id.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
    final suffix = cleanedId.length > 6
        ? cleanedId.substring(cleanedId.length - 6)
        : cleanedId.padLeft(6, '0');
    return 'BL-$compactDate-${suffix.toUpperCase()}';
  }

  static String buildPlainText(PurchaseRecord record) {
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('       BUYLOG RECEIPT')
      ..writeln('  Digital Purchase Record Book')
      ..writeln('==============================')
      ..writeln('Receipt No : ${receiptNumber(record)}')
      ..writeln('Date       : ${formatDate(record.purchaseDate)}')
      ..writeln('Store      : ${record.storeName}')
      ..writeln('Channel    : ${record.isOnline ? 'Online' : 'In-store'}')
      ..writeln('Category   : ${record.category}');

    if (record.isOnline) {
      if (record.platform.trim().isNotEmpty) {
        buffer.writeln('Platform   : ${record.platform.trim()}');
      }
      if (record.orderId.trim().isNotEmpty) {
        buffer.writeln('Order ID   : ${record.orderId.trim()}');
      }
      buffer.writeln('Status     : ${record.trackingStatus}');
    }

    buffer
      ..writeln('------------------------------')
      ..writeln('Item       : ${record.itemName}')
      ..writeln('Quantity   : ${record.quantity}')
      ..writeln('Unit Price : ${formatCurrency(record.unitPrice)}')
      ..writeln('------------------------------')
      ..writeln('TOTAL PAID : ${formatCurrency(record.totalAmount)}')
      ..writeln('==============================');

    if (record.notes.trim().isNotEmpty) {
      buffer
        ..writeln('Notes: ${record.notes.trim()}')
        ..writeln('------------------------------');
    }

    buffer.writeln('Keep this receipt for warranty');
    buffer.write('and consumer redressal claims.');
    return buffer.toString();
  }
}
