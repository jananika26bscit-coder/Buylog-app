import 'package:material_ui/material_ui.dart';

import '../providers/purchase_book_controller.dart';
import 'consumer_rights_screen.dart';
import 'monthly_history_screen.dart';
import 'refund_policies_screen.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.controller});

  final PurchaseBookController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Record Summary')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _SummaryMetricCard(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Total recorded spend',
                value: '\$${controller.totalSpent.toStringAsFixed(2)}',
                accentColor: colors.primary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.receipt_long_outlined,
                label: 'Purchase entries',
                value: '${controller.totalEntries}',
                accentColor: colors.secondary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.inventory_2_outlined,
                label: 'Total units purchased',
                value: '${controller.totalItems}',
                accentColor: colors.tertiary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.trending_up_outlined,
                label: 'Average entry value',
                value: '\$${controller.averagePurchase.toStringAsFixed(2)}',
                accentColor: colors.primary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.language_outlined,
                label: 'Online spend (${controller.onlineEntries} orders)',
                value: '\$${controller.onlineSpent.toStringAsFixed(2)}',
                accentColor: colors.secondary,
              ),
              const SizedBox(height: 12),
              _SummaryMetricCard(
                icon: Icons.local_shipping_outlined,
                label: 'Pending online deliveries',
                value: '${controller.pendingOnlineDeliveries}',
                accentColor: colors.tertiary,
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
