import 'purchase_record.dart';

class MonthlyPurchaseSummary {
  const MonthlyPurchaseSummary({
    required this.year,
    required this.month,
    required this.records,
  });

  final int year;
  final int month;
  final List<PurchaseRecord> records;

  static const List<String> _monthNames = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String get monthKey => '$year-${month.toString().padLeft(2, '0')}';

  String get label => '${_monthNames[month - 1]} $year';

  int get entryCount => records.length;

  int get totalItems =>
      records.fold<int>(0, (sum, record) => sum + record.quantity);

  int get onlineCount =>
      records.where((record) => record.isOnline).length;

  double get totalSpent =>
      records.fold<double>(0, (sum, record) => sum + record.totalAmount);

  static List<MonthlyPurchaseSummary> groupByMonth(
    List<PurchaseRecord> records,
  ) {
    final grouped = <String, List<PurchaseRecord>>{};

    for (final record in records) {
      final key =
          '${record.purchaseDate.year}-${record.purchaseDate.month.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => <PurchaseRecord>[]).add(record);
    }

    final summaries = grouped.entries.map((entry) {
      final parts = entry.key.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final monthRecords = List<PurchaseRecord>.from(entry.value)
        ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      return MonthlyPurchaseSummary(
        year: year,
        month: month,
        records: List<PurchaseRecord>.unmodifiable(monthRecords),
      );
    }).toList();

    summaries.sort((a, b) {
      final yearCompare = b.year.compareTo(a.year);
      if (yearCompare != 0) {
        return yearCompare;
      }
      return b.month.compareTo(a.month);
    });

    return summaries;
  }
}
