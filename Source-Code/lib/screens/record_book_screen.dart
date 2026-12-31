import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../providers/purchase_book_controller.dart';
import '../utils/receipt_formatter.dart';
import 'purchase_receipt_screen.dart';

class RecordBookScreen extends StatelessWidget {
  const RecordBookScreen({
    super.key,
    required this.controller,
    required this.onAddPressed,
  });

  final PurchaseBookController controller;
  final VoidCallback onAddPressed;

  Future<void> _confirmDelete(
    BuildContext context,
    PurchaseRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete purchase record?'),
          content: Text(
            'Remove "${record.itemName}" from ${record.storeName} out of your record book?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await controller.deleteRecord(record.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Record Book'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onAddPressed,
        icon: const Icon(Icons.add),
        label: const Text('Add entry'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final records = controller.records;
          if (records.isEmpty) {
            return _EmptyLedgerState(onAddPressed: onAddPressed);
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: records.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final record = records[index];
              return _PurchaseRecordCard(
                record: record,
                onViewReceipt: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PurchaseReceiptScreen(record: record),
                    ),
                  );
                },
                onDelete: () => _confirmDelete(context, record),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyLedgerState extends StatelessWidget {
  const _EmptyLedgerState({required this.onAddPressed});

  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 56,
              color: colors.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              'No purchases recorded yet',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Start logging items, stores, quantities, and prices in your digital record book.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAddPressed,
              icon: const Icon(Icons.add),
              label: const Text('Record first purchase'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PurchaseRecordCard extends StatelessWidget {
  const _PurchaseRecordCard({
    required this.record,
    required this.onViewReceipt,
    required this.onDelete,
  });

  final PurchaseRecord record;
  final VoidCallback onViewReceipt;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewReceipt,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.itemName,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${record.storeName} • ${ReceiptFormatter.formatDate(record.purchaseDate)}',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    ReceiptFormatter.formatCurrency(record.totalAmount),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Chip(
                    label: Text(record.category),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${record.quantity} × ${ReceiptFormatter.formatCurrency(record.unitPrice)}',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onViewReceipt,
                    icon: const Icon(Icons.receipt_outlined),
                    tooltip: 'Generate receipt',
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Delete record',
                  ),
                ],
              ),
              if (record.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  record.notes,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
