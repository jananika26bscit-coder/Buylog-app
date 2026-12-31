import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../providers/purchase_book_controller.dart';
import '../utils/order_tracker.dart';
import '../utils/receipt_formatter.dart';
import 'purchase_receipt_screen.dart';

class DeliveryTrackerScreen extends StatefulWidget {
  const DeliveryTrackerScreen({super.key, required this.controller});

  final PurchaseBookController controller;

  @override
  State<DeliveryTrackerScreen> createState() => _DeliveryTrackerScreenState();
}

class _DeliveryTrackerScreenState extends State<DeliveryTrackerScreen> {
  final _searchController = TextEditingController();
  String _statusFilter = 'All';

  static const List<String> _filters = <String>[
    'All',
    'Pending',
    'Delivered',
    'Returned',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editOrderDetails(PurchaseRecord order) async {
    final platformController = TextEditingController(text: order.platform);
    final orderIdController = TextEditingController(text: order.orderId);
    final notesController = TextEditingController(text: order.notes);
    String selectedStatus = order.trackingStatus;

    final updated = await showDialog<PurchaseRecord>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Update Order: ${order.itemName}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: platformController,
                      decoration: const InputDecoration(
                        labelText: 'Platform / Carrier',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: orderIdController,
                      decoration: const InputDecoration(
                        labelText: 'Order / Tracking ID',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Delivery status',
                        border: OutlineInputBorder(),
                      ),
                      items: PurchaseRecord.deliveryStatuses
                          .map(
                            (status) => DropdownMenuItem<String>(
                              value: status,
                              child: Text(status),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedStatus = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Delivery notes',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(
                      order.copyWith(
                        platform: platformController.text.trim(),
                        orderId: orderIdController.text.trim(),
                        trackingStatus: selectedStatus,
                        notes: notesController.text.trim(),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    platformController.dispose();
    orderIdController.dispose();
    notesController.dispose();

    if (updated != null) {
      await widget.controller.updateRecord(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Delivery & Order Tracker')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final allOrders = widget.controller.onlineRecords;
          final visibleOrders = OrderTracker.filterOrders(
            widget.controller.records,
            statusFilter: _statusFilter,
            query: _searchController.text,
          );
          final pending = OrderTracker.pendingCount(allOrders);
          final delivered = OrderTracker.countByStatus(allOrders, 'Delivered');
          final returned = OrderTracker.countByStatus(allOrders, 'Returned');

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Card(
                color: colors.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _OrderStat(
                        label: 'Total',
                        value: '${allOrders.length}',
                        color: colors.onPrimaryContainer,
                      ),
                      _OrderStat(
                        label: 'Pending',
                        value: '$pending',
                        color: colors.onPrimaryContainer,
                      ),
                      _OrderStat(
                        label: 'Delivered',
                        value: '$delivered',
                        color: colors.onPrimaryContainer,
                      ),
                      _OrderStat(
                        label: 'Returned',
                        value: '$returned',
                        color: colors.onPrimaryContainer,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search item, platform, or order ID',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        )
                      : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(filter),
                        selected: _statusFilter == filter,
                        onSelected: (_) =>
                            setState(() => _statusFilter = filter),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              if (allOrders.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.local_shipping_outlined,
                          size: 48,
                          color: colors.primary.withValues(alpha: 0.7),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No online orders yet',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Turn on "Online purchase" when adding a purchase to track order IDs and delivery progress here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (visibleOrders.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No orders match your current search or filter.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...visibleOrders.map((order) {
                  final progress =
                      OrderTracker.progressForStatus(order.trackingStatus);
                  final next = OrderTracker.nextStage(order.trackingStatus);
                  final isReturned = order.trackingStatus == 'Returned';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    order.itemName,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Chip(
                                  label: Text(order.trackingStatus),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor: isReturned
                                      ? colors.errorContainer
                                      : order.isPendingDelivery
                                          ? colors.tertiaryContainer
                                          : colors.primaryContainer,
                                ),
                              ],
                            ),
                            Text(
                              [
                                if (order.platform.trim().isNotEmpty)
                                  order.platform.trim(),
                                order.storeName,
                                ReceiptFormatter.formatDate(order.purchaseDate),
                              ].join(' • '),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            if (order.orderId.trim().isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Order ID: ${order.orderId.trim()}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                color: isReturned
                                    ? colors.error
                                    : colors.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: OrderTracker.deliveryStages
                                  .map(
                                    (stage) => Text(
                                      stage == 'Out for Delivery'
                                          ? 'Out'
                                          : stage,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                        fontWeight:
                                            stage == order.trackingStatus
                                                ? FontWeight.w800
                                                : FontWeight.w400,
                                        color: stage == order.trackingStatus
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (next != null)
                                  FilledButton.tonalIcon(
                                    onPressed: () =>
                                        widget.controller.updateRecord(
                                      order.copyWith(trackingStatus: next),
                                    ),
                                    icon: const Icon(
                                      Icons.arrow_forward,
                                      size: 16,
                                    ),
                                    label: Text('Mark $next'),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: () => _editOrderDetails(order),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Edit details'),
                                ),
                                IconButton(
                                  tooltip: 'Open receipt',
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            PurchaseReceiptScreen(record: order),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.receipt_outlined),
                                ),
                              ],
                            ),
                          ],
                        ),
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

class _OrderStat extends StatelessWidget {
  const _OrderStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
      ],
    );
  }
}
