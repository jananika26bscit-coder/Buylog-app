import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

enum InvoiceGroupBy { category, store, month, channel }

enum InvoiceSortBy { newestFirst, oldestFirst, highestAmount, lowestAmount }

class InvoiceFolder {
  const InvoiceFolder({
    required this.key,
    required this.title,
    required this.records,
  });

  final String key;
  final String title;
  final List<PurchaseRecord> records;

  int get count => records.length;

  double get totalAmount =>
      records.fold<double>(0, (sum, record) => sum + record.totalAmount);
}

class InvoiceOrganizer {
  const InvoiceOrganizer._();

  static const List<String> _monthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String groupLabel(InvoiceGroupBy groupBy) {
    switch (groupBy) {
      case InvoiceGroupBy.category:
        return 'Category';
      case InvoiceGroupBy.store:
        return 'Store';
      case InvoiceGroupBy.month:
        return 'Month';
      case InvoiceGroupBy.channel:
        return 'Channel';
    }
  }

  static String sortLabel(InvoiceSortBy sortBy) {
    switch (sortBy) {
      case InvoiceSortBy.newestFirst:
        return 'Newest first';
      case InvoiceSortBy.oldestFirst:
        return 'Oldest first';
      case InvoiceSortBy.highestAmount:
        return 'Highest amount';
      case InvoiceSortBy.lowestAmount:
        return 'Lowest amount';
    }
  }

  static List<PurchaseRecord> filterAndSort(
    List<PurchaseRecord> records, {
    String query = '',
    InvoiceSortBy sortBy = InvoiceSortBy.newestFirst,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = normalizedQuery.isEmpty
        ? List<PurchaseRecord>.from(records)
        : records.where((record) {
            final invoiceNo =
                ReceiptFormatter.receiptNumber(record).toLowerCase();
            return record.itemName.toLowerCase().contains(normalizedQuery) ||
                record.storeName.toLowerCase().contains(normalizedQuery) ||
                record.category.toLowerCase().contains(normalizedQuery) ||
                record.platform.toLowerCase().contains(normalizedQuery) ||
                record.orderId.toLowerCase().contains(normalizedQuery) ||
                record.notes.toLowerCase().contains(normalizedQuery) ||
                invoiceNo.contains(normalizedQuery);
          }).toList();

    filtered.sort((a, b) {
      switch (sortBy) {
        case InvoiceSortBy.newestFirst:
          return b.purchaseDate.compareTo(a.purchaseDate);
        case InvoiceSortBy.oldestFirst:
          return a.purchaseDate.compareTo(b.purchaseDate);
        case InvoiceSortBy.highestAmount:
          return b.totalAmount.compareTo(a.totalAmount);
        case InvoiceSortBy.lowestAmount:
          return a.totalAmount.compareTo(b.totalAmount);
      }
    });

    return filtered;
  }

  static List<InvoiceFolder> groupInvoices(
    List<PurchaseRecord> records, {
    InvoiceGroupBy groupBy = InvoiceGroupBy.category,
  }) {
    final grouped = <String, List<PurchaseRecord>>{};
    final titles = <String, String>{};

    for (final record in records) {
      late final String key;
      late final String title;

      switch (groupBy) {
        case InvoiceGroupBy.category:
          key = record.category.toLowerCase();
          title = record.category;
          break;
        case InvoiceGroupBy.store:
          final cleaned = record.storeName.trim();
          key = cleaned.toLowerCase();
          title = cleaned.isEmpty ? 'Unknown Store' : cleaned;
          break;
        case InvoiceGroupBy.month:
          final monthPadded = record.purchaseDate.month.toString().padLeft(2, '0');
          key = '${record.purchaseDate.year}-$monthPadded';
          title =
              '${_monthNames[record.purchaseDate.month - 1]} ${record.purchaseDate.year}';
          break;
        case InvoiceGroupBy.channel:
          key = record.isOnline ? 'online' : 'in_store';
          title = record.isOnline ? 'Online Orders' : 'In-store Receipts';
          break;
      }

      grouped.putIfAbsent(key, () => <PurchaseRecord>[]).add(record);
      titles.putIfAbsent(key, () => title);
    }

    final folders = grouped.entries
        .map(
          (entry) => InvoiceFolder(
            key: entry.key,
            title: titles[entry.key]!,
            records: List<PurchaseRecord>.unmodifiable(entry.value),
          ),
        )
        .toList();

    if (groupBy == InvoiceGroupBy.month) {
      folders.sort((a, b) => b.key.compareTo(a.key));
    } else {
      folders.sort((a, b) {
        final amountCompare = b.totalAmount.compareTo(a.totalAmount);
        if (amountCompare != 0) {
          return amountCompare;
        }
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });
    }

    return folders;
  }
}
