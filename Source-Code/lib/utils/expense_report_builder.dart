import '../models/purchase_record.dart';
import 'purchase_summary_builder.dart';
import 'receipt_formatter.dart';

enum ExpensePeriod { allTime, thisMonth, last30Days, last90Days, thisYear }

class ExpenseReportBuilder {
  const ExpenseReportBuilder._();

  static String periodLabel(ExpensePeriod period) {
    switch (period) {
      case ExpensePeriod.allTime:
        return 'All Time';
      case ExpensePeriod.thisMonth:
        return 'This Month';
      case ExpensePeriod.last30Days:
        return 'Last 30 Days';
      case ExpensePeriod.last90Days:
        return 'Last 90 Days';
      case ExpensePeriod.thisYear:
        return 'This Year';
    }
  }

  static List<PurchaseRecord> filterRecords(
    List<PurchaseRecord> records, {
    ExpensePeriod period = ExpensePeriod.allTime,
    bool? onlineOnly,
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return records.where((record) {
      if (onlineOnly != null && record.isOnline != onlineOnly) {
        return false;
      }

      switch (period) {
        case ExpensePeriod.allTime:
          return true;
        case ExpensePeriod.thisMonth:
          return record.purchaseDate.year == now.year &&
              record.purchaseDate.month == now.month;
        case ExpensePeriod.last30Days:
          final cutoff = DateTime(now.year, now.month, now.day)
              .subtract(const Duration(days: 30));
          return !record.purchaseDate.isBefore(cutoff) &&
              !record.purchaseDate.isAfter(today);
        case ExpensePeriod.last90Days:
          final cutoff = DateTime(now.year, now.month, now.day)
              .subtract(const Duration(days: 90));
          return !record.purchaseDate.isBefore(cutoff) &&
              !record.purchaseDate.isAfter(today);
        case ExpensePeriod.thisYear:
          return record.purchaseDate.year == now.year;
      }
    }).toList()
      ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
  }

  static String buildCsv(List<PurchaseRecord> records) {
    final buffer = StringBuffer()
      ..writeln('Date,Item,Store,Category,Channel,Qty,UnitPrice,Total,OrderID');

    for (final record in records) {
      final date = ReceiptFormatter.formatDate(record.purchaseDate);
      final channel = record.isOnline ? 'Online' : 'In-store';
      buffer.writeln(
        [
          date,
          _csvEscape(record.itemName),
          _csvEscape(record.storeName),
          _csvEscape(record.category),
          channel,
          '${record.quantity}',
          record.unitPrice.toStringAsFixed(2),
          record.totalAmount.toStringAsFixed(2),
          _csvEscape(record.orderId),
        ].join(','),
      );
    }

    return buffer.toString().trimRight();
  }

  static String buildReportText(
    List<PurchaseRecord> records, {
    required ExpensePeriod period,
    double refundedAmount = 0,
    DateTime? generatedAt,
  }) {
    final summary = PurchaseSummaryBuilder.build(records);
    final netSpend = (summary.totalSpent - refundedAmount).clamp(0.0, double.infinity);
    final stamp = ReceiptFormatter.formatDate(generatedAt ?? DateTime.now());

    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('  BUYLOG EXPENSE REPORT')
      ..writeln('==============================')
      ..writeln('Period     : ${periodLabel(period)}')
      ..writeln('Generated  : $stamp')
      ..writeln('Entries    : ${summary.totalEntries} (${summary.totalUnits} units)')
      ..writeln('Gross Spend: ${ReceiptFormatter.formatCurrency(summary.totalSpent)}')
      ..writeln('Refunds    : ${ReceiptFormatter.formatCurrency(refundedAmount)}')
      ..writeln('Net Expense: ${ReceiptFormatter.formatCurrency(netSpend)}')
      ..writeln('Avg / Entry: ${ReceiptFormatter.formatCurrency(summary.averageSpent)}');

    if (summary.categoryBreakdown.isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('BY CATEGORY');
      for (final item in summary.categoryBreakdown) {
        final pct = (item.share * 100).round();
        buffer.writeln(
          '- ${item.label}: ${ReceiptFormatter.formatCurrency(item.amount)} ($pct%)',
        );
      }
    }

    if (records.isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('LINE ITEMS');
      for (final r in records) {
        buffer.writeln(
          '${ReceiptFormatter.formatDate(r.purchaseDate)} | ${r.itemName} (${r.storeName}) | ${ReceiptFormatter.formatCurrency(r.totalAmount)}',
        );
      }
    }

    buffer.write('==============================');
    return buffer.toString();
  }

  static String _csvEscape(String value) {
    final needsQuotes =
        value.contains(',') || value.contains('"') || value.contains('\n');
    if (!needsQuotes) {
      return value;
    }
    return '"${value.replaceAll('"', '""')}"';
  }
}
