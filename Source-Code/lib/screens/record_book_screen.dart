import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../providers/purchase_book_controller.dart';
import '../utils/receipt_formatter.dart';
import 'category_receipts_screen.dart';
import 'invoice_organizer_screen.dart';
import 'purchase_receipt_screen.dart';

enum _RecordFilter { all, online, inStore }

class RecordBookScreen extends StatefulWidget {
  const RecordBookScreen({
    super.key,
    required this.controller,
    required this.onAddPressed,
  });

  final PurchaseBookController controller;
  final VoidCallback onAddPressed;

  @override
  State<RecordBookScreen> createState() => _RecordBookScreenState();
}

class _RecordBookScreenState extends State<RecordBookScreen> {
  _RecordFilter _filter = _RecordFilter.all;
  String? _selectedCategory;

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
      await widget.controller.deleteRecord(record.id);
    }
  }

  List<PurchaseRecord> _applyFilter(List<PurchaseRecord> records) {
    return records.where((record) {
      if (_filter == _RecordFilter.online && !record.isOnline) {
        return false;
      }
      if (_filter == _RecordFilter.inStore && record.isOnline) {
        return false;
      }
      if (_selectedCategory != null && record.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _updateStatus(PurchaseRecord record, String status) async {
    await widget.controller.updateRecord(
      record.copyWith(trackingStatus: status),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Record Book'),
        actions: [
          IconButton(
            tooltip: 'Receipts by category',
            icon: const Icon(Icons.category_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      CategoryReceiptsScreen(controller: widget.controller),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Organize invoices',
            icon: const Icon(Icons.folder_copy_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      InvoiceOrganizerScreen(controller: widget.controller),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddPressed,
        icon: const Icon(Icons.add),
        label: const Text('Add entry'),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          if (widget.controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final allRecords = widget.controller.records;
          if (allRecords.isEmpty) {
            return _EmptyLedgerState(onAddPressed: widget.onAddPressed);
          }

          final records = _applyFilter(allRecords);
          final categories = allRecords
              .map((record) => record.category)
              .toSet()
              .toList()
            ..sort();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('All (${allRecords.length})'),
                        selected: _filter == _RecordFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = _RecordFilter.all),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(
                          'Online (${widget.controller.onlineEntries})',
                        ),
                        selected: _filter == _RecordFilter.online,
                        onSelected: (_) =>
                            setState(() => _filter = _RecordFilter.online),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(
                          'In-store (${allRecords.length - widget.controller.onlineEntries})',
                        ),
                        selected: _filter == _RecordFilter.inStore,
                        onSelected: (_) =>
                            setState(() => _filter = _RecordFilter.inStore),
                      ),
                    ],
                  ),
                ),
              ),
              if (categories.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All categories'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                        ...categories.map(
                          (category) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(category),
                              selected: _selectedCategory == category,
                              onSelected: (_) => setState(
                                () => _selectedCategory = category,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: records.isEmpty
                    ? Center(
                        child: Text(
                          _selectedCategory != null
                              ? 'No receipts in $_selectedCategory match this filter.'
                              : _filter == _RecordFilter.online
                                  ? 'No online purchases recorded yet.'
                                  : 'No in-store purchases recorded yet.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: records.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final record = records[index];
                          return _PurchaseRecordCard(
                            record: record,
                            onViewReceipt: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      PurchaseReceiptScreen(record: record),
                                ),
                              );
                            },
                            onStatusSelected: (status) =>
                                _updateStatus(record, status),
                            onDelete: () => _confirmDelete(context, record),
                          );
                        },
                      ),
              ),
            ],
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
    required this.onStatusSelected,
    required this.onDelete,
  });

  final PurchaseRecord record;
  final VoidCallback onViewReceipt;
  final ValueChanged<String> onStatusSelected;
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
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(record.category),
                    visualDensity: VisualDensity.compact,
                  ),
                  if (record.isOnline) ...[
                    Chip(
                      avatar: const Icon(Icons.language_outlined, size: 16),
                      label: Text(
                        record.platform.isNotEmpty ? record.platform : 'Online',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Update delivery status',
                      onSelected: onStatusSelected,
                      itemBuilder: (context) => PurchaseRecord.deliveryStatuses
                          .map(
                            (status) => PopupMenuItem<String>(
                              value: status,
                              child: Text(status),
                            ),
                          )
                          .toList(),
                      child: Chip(
                        avatar: Icon(
                          record.isPendingDelivery
                              ? Icons.local_shipping_outlined
                              : Icons.check_circle_outline,
                          size: 16,
                        ),
                        label: Text(record.trackingStatus),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: record.isPendingDelivery
                            ? colors.secondaryContainer
                            : colors.primaryContainer,
                      ),
                    ),
                  ],
                ],
              ),
              if (record.isOnline && record.orderId.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Order ID: ${record.orderId}',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 4),
              Row(
                children: [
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
                const SizedBox(height: 4),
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
