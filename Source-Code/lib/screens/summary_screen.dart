import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/payment_controller.dart';
import '../providers/purchase_book_controller.dart';
import '../providers/return_controller.dart';
import '../providers/warranty_controller.dart';
import '../utils/purchase_summary_builder.dart';
import '../utils/receipt_formatter.dart';
import 'complete_report_screen.dart';
import 'consumer_laws_screen.dart';
import 'consumer_rights_screen.dart';
import 'expense_report_screen.dart';
import 'monthly_history_screen.dart';
import 'refund_policies_screen.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({
    super.key,
    required this.controller,
    this.warrantyController,
    this.returnController,
    this.paymentController,
  });

  final PurchaseBookController controller;
  final WarrantyController? warrantyController;
  final ReturnController? returnController;
  final PaymentController? paymentController;

  Future<void> _copySummary(BuildContext context, String reportText) async {
    await Clipboard.setData(ClipboardData(text: reportText));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Purchase summary copied to clipboard')),
      );
    }
  }

  void _showSummaryDialog(BuildContext context, String reportText) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Generated Purchase Summary'),
          content: SingleChildScrollView(
            child: SelectableText(
              reportText,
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
                await _copySummary(dialogContext, reportText);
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
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Summary'),
        actions: [
          IconButton(
            tooltip: 'Generate summary report',
            icon: const Icon(Icons.description_outlined),
            onPressed: () {
              final report = PurchaseSummaryBuilder.build(controller.records);
              _showSummaryDialog(context, report.buildPlainText());
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final report = PurchaseSummaryBuilder.build(controller.records);
          final reportText = report.buildPlainText();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _SummaryMetricCard(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Total recorded spend',
                value: ReceiptFormatter.formatCurrency(report.totalSpent),
                accentColor: colors.primary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.receipt_long_outlined,
                label: 'Purchase entries',
                value: '${report.totalEntries}',
                accentColor: colors.secondary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.inventory_2_outlined,
                label: 'Total units purchased',
                value: '${report.totalUnits}',
                accentColor: colors.tertiary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.trending_up_outlined,
                label: 'Average entry value',
                value: ReceiptFormatter.formatCurrency(report.averageSpent),
                accentColor: colors.primary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.language_outlined,
                label: 'Online spend (${report.onlineCount} orders)',
                value: ReceiptFormatter.formatCurrency(report.onlineSpent),
                accentColor: colors.secondary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.local_shipping_outlined,
                label: 'Pending online deliveries',
                value: '${controller.pendingOnlineDeliveries}',
                accentColor: colors.tertiary,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _showSummaryDialog(context, reportText),
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('Generate report'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copySummary(context, reportText),
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Copy summary'),
                    ),
                  ),
                ],
              ),
              if (report.highestPurchase != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Spend highlights',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Highest: ${report.highestPurchase!.itemName} (${ReceiptFormatter.formatCurrency(report.highestPurchase!.totalAmount)})',
                          style: theme.textTheme.bodyMedium,
                        ),
                        if (report.lowestPurchase != null)
                          Text(
                            'Lowest: ${report.lowestPurchase!.itemName} (${ReceiptFormatter.formatCurrency(report.lowestPurchase!.totalAmount)})',
                            style: theme.textTheme.bodyMedium,
                          ),
                        Text(
                          'In-store: ${report.inStoreCount} (${ReceiptFormatter.formatCurrency(report.inStoreSpent)})',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if (report.categoryBreakdown.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Category breakdown',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        ...report.categoryBreakdown.map(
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
                                      '${item.label} (${item.count})',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${ReceiptFormatter.formatCurrency(item.amount)} (${(item.share * 100).round()}%)',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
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
              ],
              if (report.topStores.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Top stores',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        ...report.topStores.map(
                          (store) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${store.label} (${store.count}x)',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                Text(
                                  ReceiptFormatter.formatCurrency(store.amount),
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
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
              ],
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: const Icon(Icons.summarize_outlined),
                  ),
                  title: const Text(
                    'Complete Purchase Record Report',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Full archive across purchases, warranties, returns, and payments',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CompleteReportScreen(
                          purchaseController: controller,
                          warrantyController: warrantyController,
                          returnController: returnController,
                          paymentController: paymentController,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.tertiaryContainer,
                    foregroundColor: colors.onTertiaryContainer,
                    child: const Icon(Icons.assessment_outlined),
                  ),
                  title: const Text(
                    'Shopping Expense Report',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Filter by period/channel, view net spend, and export CSV',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ExpenseReportScreen(controller: controller),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    child: const Icon(Icons.calendar_month_outlined),
                  ),
                  title: const Text(
                    'Monthly Purchase History',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Compare monthly totals, trends, and itemized entries',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            MonthlyHistoryScreen(controller: controller),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    foregroundColor: colors.onSecondaryContainer,
                    child: const Icon(Icons.gavel_outlined),
                  ),
                  title: const Text(
                    'Consumer Purchase Rights Guide',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Safety, billing clarity, warranties, and redressal',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ConsumerRightsScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.tertiaryContainer,
                    foregroundColor: colors.onTertiaryContainer,
                    child: const Icon(Icons.assignment_return_outlined),
                  ),
                  title: const Text(
                    'Refund Policies Guide',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Return windows, timelines, exclusions, and proof needed',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RefundPoliciesScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.secondaryContainer,
                    foregroundColor: colors.onSecondaryContainer,
                    child: const Icon(Icons.balance_outlined),
                  ),
                  title: const Text(
                    'Consumer Protection Laws',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Product liability, unfair practices, and dispute tiers',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ConsumerLawsScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'All entries are saved locally on this device using offline-first storage so your purchase record book is always available.',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: accentColor.withValues(alpha: 0.14),
          foregroundColor: accentColor,
          child: Icon(icon),
        ),
        title: Text(label, style: theme.textTheme.bodyMedium),
        trailing: Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
