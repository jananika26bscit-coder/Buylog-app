import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../models/warranty_record.dart';
import '../providers/warranty_controller.dart';
import '../utils/receipt_formatter.dart';

class WarrantyRecordScreen extends StatefulWidget {
  const WarrantyRecordScreen({
    super.key,
    this.controller,
    this.initialPurchase,
  });

  final WarrantyController? controller;
  final PurchaseRecord? initialPurchase;

  @override
  State<WarrantyRecordScreen> createState() => _WarrantyRecordScreenState();
}

enum _WarrantyFilter { all, active, expiringSoon, expired }

class _WarrantyRecordScreenState extends State<WarrantyRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _storeController = TextEditingController();
  final _providerController = TextEditingController();
  final _serialController = TextEditingController();
  final _notesController = TextEditingController();

  late final WarrantyController _controller;
  late final bool _ownsController;
  DateTime _purchaseDate = DateTime.now();
  int _durationMonths = 12;
  bool _isSaving = false;
  WarrantyRecord? _latestGenerated;
  _WarrantyFilter _filter = _WarrantyFilter.all;

  List<WarrantyRecord> _filteredRecords(List<WarrantyRecord> records) {
    switch (_filter) {
      case _WarrantyFilter.active:
        return records
            .where((r) => r.status() == WarrantyStatus.active)
            .toList();
      case _WarrantyFilter.expiringSoon:
        return records
            .where((r) => r.status() == WarrantyStatus.expiringSoon)
            .toList();
      case _WarrantyFilter.expired:
        return records
            .where((r) => r.status() == WarrantyStatus.expired)
            .toList();
      case _WarrantyFilter.all:
        return records;
    }
  }

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? WarrantyController();
    if (_ownsController) {
      _controller.loadRecords();
    }

    final purchase = widget.initialPurchase;
    if (purchase != null) {
      _itemController.text = purchase.itemName;
      _storeController.text = purchase.storeName;
      _purchaseDate = purchase.purchaseDate;
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    _storeController.dispose();
    _providerController.dispose();
    _serialController.dispose();
    _notesController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _purchaseDate = picked);
    }
  }

  Future<void> _generateWarranty() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    final record = WarrantyRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      purchaseId: widget.initialPurchase?.id ?? '',
      itemName: _itemController.text.trim(),
      storeName: _storeController.text.trim(),
      purchaseDate: _purchaseDate,
      durationMonths: _durationMonths,
      providerName: _providerController.text.trim(),
      serialNumber: _serialController.text.trim(),
      termsNotes: _notesController.text.trim(),
    );

    try {
      await _controller.addRecord(record);
      if (mounted) {
        setState(() => _latestGenerated = record);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Warranty record generated and saved')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _copyWarranty(WarrantyRecord record) async {
    await Clipboard.setData(ClipboardData(text: record.buildPlainText()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Warranty certificate copied')),
      );
    }
  }

  Color _statusColor(ColorScheme colors, WarrantyStatus status) {
    switch (status) {
      case WarrantyStatus.active:
        return colors.primary;
      case WarrantyStatus.expiringSoon:
        return colors.tertiary;
      case WarrantyStatus.expired:
        return colors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Warranty Records')),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final active = _controller.activeCount();
          final expiring = _controller.expiringSoonCount();
          final expired = _controller.expiredCount();
          final visibleRecords = _filteredRecords(_controller.records);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              if (_controller.records.isNotEmpty) ...[
                Card(
                  color: colors.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            Text(
                              '$active',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primary,
                              ),
                            ),
                            const Text('Active'),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              '$expiring',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.tertiary,
                              ),
                            ),
                            const Text('Expiring'),
                          ],
                        ),
                        Column(
                          children: [
                            Text(
                              '$expired',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.error,
                              ),
                            ),
                            const Text('Expired'),
                          ],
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
                          'Generate warranty record',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _itemController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Product name',
                            prefixIcon: Icon(Icons.devices_other_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Enter product name'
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
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Enter seller or store'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            'Purchase date: ${ReceiptFormatter.formatDate(_purchaseDate)}',
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<int>(
                          initialValue: _durationMonths,
                          decoration: const InputDecoration(
                            labelText: 'Warranty duration',
                            prefixIcon: Icon(Icons.verified_user_outlined),
                            border: OutlineInputBorder(),
                          ),
                          items: WarrantyRecord.commonDurations
                              .map(
                                (months) => DropdownMenuItem<int>(
                                  value: months,
                                  child: Text(
                                    months >= 12 && months % 12 == 0
                                        ? '$months months (${months ~/ 12} ${months == 12 ? 'year' : 'years'})'
                                        : '$months months',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _durationMonths = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _providerController,
                          decoration: const InputDecoration(
                            labelText: 'Brand / Warranty provider (optional)',
                            prefixIcon: Icon(Icons.shield_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _serialController,
                          decoration: const InputDecoration(
                            labelText: 'Serial number (optional)',
                            prefixIcon: Icon(Icons.qr_code_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Coverage / terms notes (optional)',
                            hintText: 'e.g., Parts & labor, excludes physical damage',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _isSaving ? null : _generateWarranty,
                          icon: const Icon(Icons.workspace_premium_outlined),
                          label: Text(
                            _isSaving
                                ? 'Generating...'
                                : 'Generate warranty record',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_latestGenerated != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GENERATED: ${_latestGenerated!.warrantyCode}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_latestGenerated!.itemName} • Valid until ${ReceiptFormatter.formatDate(_latestGenerated!.expiryDate)}',
                          style: TextStyle(color: colors.onPrimaryContainer),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonalIcon(
                          onPressed: () => _copyWarranty(_latestGenerated!),
                          icon: const Icon(Icons.copy_outlined),
                          label: const Text('Copy certificate'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Saved warranties (${_controller.records.length})',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (_controller.records.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('All (${_controller.records.length})'),
                        selected: _filter == _WarrantyFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = _WarrantyFilter.all),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('Active ($active)'),
                        selected: _filter == _WarrantyFilter.active,
                        onSelected: (_) =>
                            setState(() => _filter = _WarrantyFilter.active),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('Expiring ($expiring)'),
                        selected: _filter == _WarrantyFilter.expiringSoon,
                        onSelected: (_) => setState(
                          () => _filter = _WarrantyFilter.expiringSoon,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('Expired ($expired)'),
                        selected: _filter == _WarrantyFilter.expired,
                        onSelected: (_) =>
                            setState(() => _filter = _WarrantyFilter.expired),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (_controller.records.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No warranty records saved yet. Generate one above or from any purchase receipt.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else if (visibleRecords.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No warranties match the selected period filter.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ...visibleRecords.map((record) {
                  final status = record.status();
                  final color = _statusColor(colors, status);
                  final remaining = record.daysRemaining();
                  final progress = record.elapsedProgress();
                  final remainingText = remaining < 0
                      ? 'Expired ${remaining.abs()} days ago'
                      : '$remaining days left';

                  return Padding(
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
                                Chip(
                                  label: Text(record.statusLabel()),
                                  labelStyle: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            Text(
                              '${record.warrantyCode} • ${record.storeName}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Expires ${ReceiptFormatter.formatDate(record.expiryDate)} ($remainingText)',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(progress * 100).round()}% of ${record.durationMonths}-month period elapsed',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            if (record.serialNumber.isNotEmpty)
                              Text(
                                'Serial: ${record.serialNumber}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () => _copyWarranty(record),
                                  icon: const Icon(Icons.copy_outlined),
                                  tooltip: 'Copy certificate',
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _controller.deleteRecord(record.id),
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete warranty',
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
