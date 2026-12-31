import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/purchase_book_controller.dart';
import '../providers/return_controller.dart';
import '../utils/expense_report_builder.dart';
import '../utils/purchase_summary_builder.dart';
import '../utils/receipt_formatter.dart';

class ExpenseReportScreen extends StatefulWidget {
  const ExpenseReportScreen({
    super.key,
    required this.controller,
    this.returnController,
  });

  final PurchaseBookController controller;
  final ReturnController? returnController;

  @override
  State<ExpenseReportScreen> createState() => _ExpenseReportScreenState();
}

class _ExpenseReportScreenState extends State<ExpenseReportScreen> {
  ExpensePeriod _period = ExpensePeriod.allTime;
  bool? _onlineOnly;

  Future<void> _copyContent(String label, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label copied to clipboard')),
      );
    }
  }

  void _showPreview(String title, String content) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: SelectableText(
              content,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () async {
                await _copyContent(title, content);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              icon: const Icon(Icons.copy_outlined),
              label: const Text('Copy'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Shopping Expense Report')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final filtered = ExpenseReportBuilder.filterRecords(
            widget.controller.records,
            period: _period,
            onlineOnly: _onlineOnly,
          );
          final summary = PurchaseSummaryBuilder.build(filtered);
          final refunded = widget.returnController?.totalRefunded ?? 0;
          final netSpend =
              (summary.totalSpent - refunded).clamp(0.0, double.infinity);
          final reportText = ExpenseReportBuilder.buildReportText(
            filtered,
            period: _period,
            refundedAmount: refunded,
          );
          final csvText = ExpenseReportBuilder.buildCsv(filtered);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ExpensePeriod.values.map((period) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(ExpenseReportBuilder.periodLabel(period)),
                        selected: _period == period,
                        onSelected: (_) => setState(() => _period = period),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All channels'),
                    selected: _onlineOnly == null,
                    onSelected: (_) => setState(() => _onlineOnly = null),
                  ),
                  ChoiceChip(
                    label: const Text('Online'),
                    selected: _onlineOnly == true,
                    onSelected: (_) => setState(() => _onlineOnly = true),
                  ),
                  ChoiceChip(
                    label: const Text('In-store'),
                    selected: _onlineOnly == false,
                    onSelected: (_) => setState(() => _onlineOnly = false),
                  ),
                ],
              ),
              const SizedBox(height: 14),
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
                    Text(
                      ExpenseReportBuilder.periodLabel(_period).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ReceiptFormatter.formatCurrency(summary.totalSpent),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${summary.totalEntries} entries • ${summary.totalUnits} units • Avg ${ReceiptFormatter.formatCurrency(summary.averageSpent)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    if (refunded > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Net after ${ReceiptFormatter.formatCurrency(refunded)} refunds: ${ReceiptFormatter.formatCurrency(netSpend)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          _showPreview('Expense Report', reportText),
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('View report'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showPreview('CSV Export', csvText),
                      icon: const Icon(Icons.table_chart_outlined),
                      label: const Text('Export CSV'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (summary.categoryBreakdown.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No expenses found for this period and channel filter.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Expense by category',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        ...summary.categoryBreakdown.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.label,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${ReceiptFormatter.formatCurrency(item.amount)} (${(item.share * 100).round()}%)',
                                      style: TextStyle(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: item.share.clamp(0.0, 1.0),
                                    minHeight: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Itemized expenses (${filtered.length})',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...filtered.map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          record.isOnline
                              ? Icons.language_outlined
                              : Icons.store_outlined,
                          color: colors.primary,
                        ),
                        title: Text(
                          record.itemName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${ReceiptFormatter.formatDate(record.purchaseDate)} • ${record.storeName} • ${record.category}',
                        ),
                        trailing: Text(
                          ReceiptFormatter.formatCurrency(record.totalAmount),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
