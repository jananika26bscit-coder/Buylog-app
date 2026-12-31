import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/payment_detail.dart';
import '../models/purchase_record.dart';
import '../providers/payment_controller.dart';
import '../utils/receipt_formatter.dart';
import 'payment_confirmation_screen.dart';

class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({
    super.key,
    this.controller,
    this.initialPurchase,
  });

  final PaymentController? controller;
  final PurchaseRecord? initialPurchase;

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _providerController = TextEditingController();
  final _maskedRefController = TextEditingController();
  final _txnIdController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  late final PaymentController _controller;
  late final bool _ownsController;
  String _method = PaymentDetail.methods.first;
  String _status = PaymentDetail.statuses.first;
  DateTime _paymentDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? PaymentController();
    if (_ownsController) {
      _controller.loadRecords();
    }

    final purchase = widget.initialPurchase;
    if (purchase != null) {
      _itemController.text = purchase.itemName;
      _amountController.text = purchase.totalAmount.toStringAsFixed(2);
      _paymentDate = purchase.purchaseDate;
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    _providerController.dispose();
    _maskedRefController.dispose();
    _txnIdController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }

  Future<void> _savePayment() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);
    final record = PaymentDetail(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      purchaseId: widget.initialPurchase?.id ?? '',
      itemName: _itemController.text.trim(),
      method: _method,
      provider: _providerController.text.trim(),
      maskedReference: _maskedRefController.text.trim(),
      transactionId: _txnIdController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      paymentDate: _paymentDate,
      status: _status,
      notes: _notesController.text.trim(),
    );

    try {
      await _controller.addRecord(record);
      _providerController.clear();
      _maskedRefController.clear();
      _txnIdController.clear();
      _notesController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment details saved locally')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _copyPayment(PaymentDetail record) async {
    await Clipboard.setData(ClipboardData(text: record.buildPlainText()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment record copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Digital Payment Details')),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Card(
                color: colors.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        color: colors.onTertiaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Privacy note: Never enter full card numbers, CVVs, PINs, or passwords. Store only last 4 digits, payment method, and transaction reference IDs.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onTertiaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_controller.records.isNotEmpty) ...[
                Card(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total paid logged',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            Text(
                              ReceiptFormatter.formatCurrency(
                                _controller.totalPaid,
                              ),
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        Chip(
                          label: Text(
                            '${_controller.pendingCount} pending',
                          ),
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
                          'Log payment reference',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _itemController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Purchase / item description',
                            prefixIcon: Icon(Icons.shopping_bag_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter item description'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _method,
                          decoration: const InputDecoration(
                            labelText: 'Payment method',
                            prefixIcon: Icon(Icons.payments_outlined),
                            border: OutlineInputBorder(),
                          ),
                          items: PaymentDetail.methods
                              .map(
                                (item) => DropdownMenuItem<String>(
                                  value: item,
                                  child: Text(item),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _method = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _providerController,
                          decoration: const InputDecoration(
                            labelText: 'Bank / App / Network (optional)',
                            hintText: 'e.g., GPay, Visa, HDFC',
                            prefixIcon: Icon(Icons.account_balance_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _maskedRefController,
                          decoration: const InputDecoration(
                            labelText: 'Masked reference / last 4 digits',
                            hintText: 'e.g., **** 4321',
                            prefixIcon: Icon(Icons.credit_card_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _txnIdController,
                          decoration: const InputDecoration(
                            labelText: 'Transaction / UTR ID (optional)',
                            hintText: 'e.g., UTR20261231001',
                            prefixIcon: Icon(Icons.tag_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _amountController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Amount paid',
                                  prefixText: '\$ ',
                                  border: OutlineInputBorder(),
                                ),
                                validator: (v) {
                                  final parsed =
                                      double.tryParse((v ?? '').trim());
                                  if (parsed == null || parsed < 0) {
                                    return 'Enter >= 0';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _status,
                                decoration: const InputDecoration(
                                  labelText: 'Status',
                                  border: OutlineInputBorder(),
                                ),
                                items: PaymentDetail.statuses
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
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            'Payment date: ${ReceiptFormatter.formatDate(_paymentDate)}',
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
                          onPressed: _isSaving ? null : _savePayment,
                          icon: const Icon(Icons.save_outlined),
                          label: Text(
                            _isSaving ? 'Saving...' : 'Save payment details',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Saved payment records (${_controller.records.length})',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (_controller.records.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No payment details recorded yet.',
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
                                    record.amount,
                                  ),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${record.method}${record.provider.isNotEmpty ? ' • ${record.provider}' : ''} • ${ReceiptFormatter.formatDate(record.paymentDate)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            if (record.maskedReference.isNotEmpty ||
                                record.transactionId.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                [
                                  if (record.maskedReference.isNotEmpty)
                                    record.maskedReference,
                                  if (record.transactionId.isNotEmpty)
                                    'Txn: ${record.transactionId}',
                                ].join(' • '),
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                            Row(
                              children: [
                                Chip(
                                  label: Text(record.status),
                                  visualDensity: VisualDensity.compact,
                                ),
                                const Spacer(),
                                IconButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            PaymentConfirmationScreen(
                                          payment: record,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.verified_outlined),
                                  tooltip: 'Generate confirmation',
                                ),
                                IconButton(
                                  onPressed: () => _copyPayment(record),
                                  icon: const Icon(Icons.copy_outlined),
                                  tooltip: 'Copy payment record',
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _controller.deleteRecord(record.id),
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete payment record',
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
