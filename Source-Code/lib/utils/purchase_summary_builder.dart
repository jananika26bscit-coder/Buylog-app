import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

class SummaryBreakdownItem {
  const SummaryBreakdownItem({
    required this.label,
    required this.count,
    required this.amount,
    required this.share,
  });

  final String label;
  final int count;
  final double amount;
  final double share;
}

class PurchaseSummaryReport {
  const PurchaseSummaryReport({
    required this.totalEntries,
    required this.totalUnits,
    required this.totalSpent,
    required this.averageSpent,
    required this.onlineCount,
    required this.onlineSpent,
    required this.inStoreCount,
    required this.inStoreSpent,
    required this.highestPurchase,
    required this.lowestPurchase,
    required this.categoryBreakdown,
    required this.topStores,
  });

  final int totalEntries;
  final int totalUnits;
  final double totalSpent;
  final double averageSpent;
  final int onlineCount;
  final double onlineSpent;
  final int inStoreCount;
  final double inStoreSpent;
  final PurchaseRecord? highestPurchase;
  final PurchaseRecord? lowestPurchase;
  final List<SummaryBreakdownItem> categoryBreakdown;
  final List<SummaryBreakdownItem> topStores;

  String buildPlainText({DateTime? generatedAt}) {
    final stamp = ReceiptFormatter.formatDate(generatedAt ?? DateTime.now());
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('   BUYLOG PURCHASE SUMMARY')
      ..writeln('==============================')
      ..writeln('Generated  : $stamp')
      ..writeln('Entries    : $totalEntries ($totalUnits units)')
      ..writeln('Total      : ${ReceiptFormatter.formatCurrency(totalSpent)}')
      ..writeln('Average    : ${ReceiptFormatter.formatCurrency(averageSpent)}')
      ..writeln(
        'Online     : $onlineCount (${ReceiptFormatter.formatCurrency(onlineSpent)})',
      )
      ..writeln(
        'In-store   : $inStoreCount (${ReceiptFormatter.formatCurrency(inStoreSpent)})',
      );

    if (highestPurchase != null) {
      buffer.writeln(
        'Highest    : ${highestPurchase!.itemName} (${ReceiptFormatter.formatCurrency(highestPurchase!.totalAmount)})',
      );
    }
    if (lowestPurchase != null) {
      buffer.writeln(
        'Lowest     : ${lowestPurchase!.itemName} (${ReceiptFormatter.formatCurrency(lowestPurchase!.totalAmount)})',
      );
    }

    if (categoryBreakdown.isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('SPEND BY CATEGORY');
      for (final item in categoryBreakdown) {
        final pct = (item.share * 100).round();
        buffer.writeln(
          '- ${item.label}: ${ReceiptFormatter.formatCurrency(item.amount)} ($pct%, ${item.count}x)',
        );
      }
    }

    if (topStores.isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('TOP STORES');
      for (final store in topStores) {
        buffer.writeln(
          '- ${store.label}: ${ReceiptFormatter.formatCurrency(store.amount)} (${store.count}x)',
        );
      }
    }

    buffer.write('==============================');
    return buffer.toString();
  }
}

class PurchaseSummaryBuilder {
  const PurchaseSummaryBuilder._();

  static PurchaseSummaryReport build(
    List<PurchaseRecord> records, {
    int maxStores = 5,
  }) {
    if (records.isEmpty) {
      return const PurchaseSummaryReport(
        totalEntries: 0,
        totalUnits: 0,
        totalSpent: 0,
        averageSpent: 0,
        onlineCount: 0,
        onlineSpent: 0,
        inStoreCount: 0,
        inStoreSpent: 0,
        highestPurchase: null,
        lowestPurchase: null,
        categoryBreakdown: <SummaryBreakdownItem>[],
        topStores: <SummaryBreakdownItem>[],
      );
    }

    var totalUnits = 0;
    var totalSpent = 0.0;
    var onlineCount = 0;
    var onlineSpent = 0.0;
    var inStoreCount = 0;
    var inStoreSpent = 0.0;
    PurchaseRecord highest = records.first;
    PurchaseRecord lowest = records.first;

    final categoryTotals = <String, double>{};
    final categoryCounts = <String, int>{};
    final storeTotals = <String, double>{};
    final storeCounts = <String, int>{};

    for (final record in records) {
      final amount = record.totalAmount;
      totalUnits += record.quantity;
      totalSpent += amount;

      if (record.isOnline) {
        onlineCount++;
        onlineSpent += amount;
      } else {
        inStoreCount++;
        inStoreSpent += amount;
      }

      if (amount > highest.totalAmount) {
        highest = record;
      }
      if (amount < lowest.totalAmount) {
        lowest = record;
      }

      categoryTotals[record.category] =
          (categoryTotals[record.category] ?? 0) + amount;
      categoryCounts[record.category] =
          (categoryCounts[record.category] ?? 0) + 1;

      final storeKey = record.storeName.trim().isEmpty
          ? 'Unknown Store'
          : record.storeName.trim();
      storeTotals[storeKey] = (storeTotals[storeKey] ?? 0) + amount;
      storeCounts[storeKey] = (storeCounts[storeKey] ?? 0) + 1;
    }

    final categories = categoryTotals.entries.map((entry) {
      final share = totalSpent > 0 ? entry.value / totalSpent : 0.0;
      return SummaryBreakdownItem(
        label: entry.key,
        count: categoryCounts[entry.key] ?? 0,
        amount: entry.value,
        share: share,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    final stores = storeTotals.entries.map((entry) {
      final share = totalSpent > 0 ? entry.value / totalSpent : 0.0;
      return SummaryBreakdownItem(
        label: entry.key,
        count: storeCounts[entry.key] ?? 0,
        amount: entry.value,
        share: share,
      );
    }).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return PurchaseSummaryReport(
      totalEntries: records.length,
      totalUnits: totalUnits,
      totalSpent: totalSpent,
      averageSpent: totalSpent / records.length,
      onlineCount: onlineCount,
      onlineSpent: onlineSpent,
      inStoreCount: inStoreCount,
      inStoreSpent: inStoreSpent,
      highestPurchase: highest,
      lowestPurchase: lowest,
      categoryBreakdown: List<SummaryBreakdownItem>.unmodifiable(categories),
      topStores: List<SummaryBreakdownItem>.unmodifiable(
        stores.take(maxStores).toList(),
      ),
    );
  }
}
