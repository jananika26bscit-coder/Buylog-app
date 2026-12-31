import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../models/return_record.dart';
import '../providers/return_controller.dart';
import '../utils/receipt_formatter.dart';

class ReturnRecordScreen extends StatefulWidget {
  const ReturnRecordScreen({
    super.key,
    this.controller,
    this.initialPurchase,
  });

  final ReturnController? controller;
  final PurchaseRecord? initialPurchase;

  @override
  State<ReturnRecordScreen> createState() => _ReturnRecordScreenState();
}

class _ReturnRecordScreenState extends State<ReturnRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _storeController = TextEditingController();
  final _amountController = TextEditingController();
  final _trackingController = TextEditingController();
  final _notesController = TextEditingController();

  late final ReturnController _controller;
  late final bool _ownsController;
  DateTime _returnDate = DateTime.now();
  String _reason = ReturnRecord.reasons.first;
  String _refundMethod = ReturnRecord.refundMethods.first;
  String _status = ReturnRecord.statuses.first;
  bool _isSaving = false;
  ReturnRecord? _latestCreated;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ReturnController();
    if (_ownsController) {
      _controller.loadRecords();
    }

    final purchase = widget.initialPurchase;
    if (purchase != null) {
      _itemController.text = purchase.itemName;
      _storeController.text = purchase.storeName;
      _amountController.text = purchase.totalAmount.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    _storeController.dispose();
    _amountController.dispose();
    _trackingController.dispose();
    _notesController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _returnDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _returnDate = picked);
    }
  }

  Future<void> _saveReturn() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    final record = ReturnRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      purchaseId: widget.initialPurchase?.id ?? '',
      itemName: _itemController.text.trim(),
      storeName: _storeController.text.trim(),
      returnDate: _returnDate,
      reason: _reason,
      refundMethod: _refundMethod,
      refundAmount: double.parse(_amountController.text.trim()),
      status: _status,
      trackingNote: _trackingController.text.trim(),
      notes: _notesController.text.trim(),
    );

    try {
      await _controller.addRecord(record);
      if (mounted) {
        setState(() => _latestCreated = record);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product return record created')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _copyReturnSlip(ReturnRecord record) async {
    await Clipboard.setData(ClipboardData(text: record.buildPlainText()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Return record slip copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Product Return Records')),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              if (_controller.records.isNotEmpty) ...[
                Card(
                  color: colors.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ReturnStat(
                          label: 'Open',
                          value: '${_controller.openCount}',
                          color: colors.onSecondaryContainer,
                        ),
                        _ReturnStat(
                          label: 'Pending',
                          value: ReceiptFormatter.formatCurrency(
                            _controller.pendingRefundAmount,
                          ),
                          color: colors.onSecondaryContainer,
                        ),
                        _ReturnStat(
                          label: 'Refunded',
                          value: ReceiptFormatter.formatCurrency(
                            _controller.totalRefunded,
                          ),
                          color: colors.onSecondaryContainer,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Form(
                key: _formKey,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Create return record',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _itemController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Returned item',
                            prefixIcon: Icon(Icons.assignment_return_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter item name'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _storeController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Seller / Store',
                            prefixIcon: Icon(Icons.store_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter store or seller'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Expected refund amount',
                            prefixText: '\$ ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            final parsed = double.tryParse((v ?? '').trim());
                            if (parsed == null || parsed < 0) {
                              return 'Enter >= 0';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            'Return date: ${ReceiptFormatter.formatDate(_returnDate)}',
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _reason,
                          decoration: const InputDecoration(
                            labelText: 'Return reason',
                            border: OutlineInputBorder(),
                          ),
                          items: ReturnRecord.reasons
                              .map(
                                (item) => DropdownMenuItem<String>(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _reason = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _refundMethod,
                          decoration: const InputDecoration(
                            labelText: 'Refund method',
                            border: OutlineInputBorder(),
                          ),
                          items: ReturnRecord.refundMethods
                              .map(
                                (item) => DropdownMenuItem<String>(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _refundMethod = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _status,
                          decoration: const InputDecoration(
                            labelText: 'Return status',
                            border: OutlineInputBorder(),
                          ),
                          items: ReturnRecord.statuses
                              .map(
                                (item) => DropdownMenuItem<String>(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _status = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _trackingController,
                          decoration: const InputDecoration(
                            labelText: 'Courier / RMA reference (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Notes (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _isSaving ? null : _saveReturn,
                          icon: const Icon(Icons.assignment_turned_in_outlined),
                          label: Text(
                            _isSaving ? 'Saving...' : 'Save return record',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_latestCreated != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CREATED: ${_latestCreated!.returnCode}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_latestCreated!.itemName} • ${ReceiptFormatter.formatCurrency(_latestCreated!.refundAmount)} (${_latestCreated!.status})',
                          style: TextStyle(color: colors.onPrimaryContainer),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonalIcon(
                          onPressed: () => _copyReturnSlip(_latestCreated!),
                          icon: const Icon(Icons.copy_outlined),
                          label: const Text('Copy return slip'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Saved returns (${_controller.records.length})',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (_controller.records.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No product returns logged yet. Create one above or from any purchase receipt.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ..._controller.records.map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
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
                                    record.itemName,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Text(
                                  ReceiptFormatter.formatCurrency(
                                    record.refundAmount,
                                  ),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${record.returnCode} • ${record.storeName} • ${ReceiptFormatter.formatDate(record.returnDate)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Chip(
                                  label: Text(record.reason),
                                  visualDensity: VisualDensity.compact,
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Update return status',
                                  onSelected: (status) => _controller
                                      .updateRecord(
                                        record.copyWith(status: status),
                                      ),
                                  itemBuilder: (context) => ReturnRecord
                                      .statuses
                                      .map(
                                        (s) => PopupMenuItem<String>(
                                          value: s,
                                          child: Text(s),
                                        ),
                                      )
                                      .toList(),
                                  child: Chip(
                                    label: Text(record.status),
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: record.isOpen
                                        ? colors.tertiaryContainer
                                        : colors.primaryContainer,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () => _copyReturnSlip(record),
                                  icon: const Icon(Icons.copy_outlined),
                                  tooltip: 'Copy return slip',
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _controller.deleteRecord(record.id),
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete return',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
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

class _ReturnStat extends StatelessWidget {
  const _ReturnStat({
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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
