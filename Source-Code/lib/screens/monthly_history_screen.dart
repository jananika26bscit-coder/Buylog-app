import 'package:material_ui/material_ui.dart';

import '../models/monthly_summary.dart';
import '../providers/purchase_book_controller.dart';
import '../utils/receipt_formatter.dart';
import 'purchase_receipt_screen.dart';

class MonthlyHistoryScreen extends StatelessWidget {
  const MonthlyHistoryScreen({super.key, required this.controller});

  final PurchaseBookController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Purchase History')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final summaries =
              MonthlyPurchaseSummary.groupByMonth(controller.records);

          if (summaries.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 56,
                      color: colors.primary.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No monthly history yet',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Record purchases in your ledger to view month-by-month totals and history.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final maxMonthSpend = summaries
              .map((s) => s.totalSpent)
              .fold<double>(0, (prev, curr) => curr > prev ? curr : prev);
          final averageMonthlySpend = summaries
                  .fold<double>(0, (sum, s) => sum + s.totalSpent) /
              summaries.length;
          final highestMonth = summaries.reduce(
            (a, b) => a.totalSpent >= b.totalSpent ? a : b,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MONTHLY OVERVIEW',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${summaries.length} ${summaries.length == 1 ? 'month' : 'months'} tracked',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Average: ${ReceiptFormatter.formatCurrency(averageMonthlySpend)} / month',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Highest: ${highestMonth.label} (${ReceiptFormatter.formatCurrency(highestMonth.totalSpent)})',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...summaries.map((summary) {
                final ratio = maxMonthSpend > 0
                    ? (summary.totalSpent / maxMonthSpend).clamp(0.0, 1.0)
                    : 0.0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: const Icon(Icons.calendar_month_outlined),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              summary.label,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            ReceiptFormatter.formatCurrency(summary.totalSpent),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '${summary.entryCount} ${summary.entryCount == 1 ? 'entry' : 'entries'} • ${summary.totalItems} items${summary.onlineCount > 0 ? ' • ${summary.onlineCount} online' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                      children: summary.records.map((record) {
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            record.isOnline
                                ? Icons.local_shipping_outlined
                                : Icons.shopping_bag_outlined,
                            color: colors.primary,
                          ),
                          title: Text(
                            record.itemName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${ReceiptFormatter.formatDate(record.purchaseDate)} • ${record.storeName}',
                          ),
                          trailing: Text(
                            ReceiptFormatter.formatCurrency(record.totalAmount),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PurchaseReceiptScreen(record: record),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
