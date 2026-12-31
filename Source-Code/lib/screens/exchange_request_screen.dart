import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../utils/exchange_request_builder.dart';
import '../utils/receipt_formatter.dart';

class ExchangeRequestScreen extends StatefulWidget {
  const ExchangeRequestScreen({super.key, this.initialPurchase});

  final PurchaseRecord? initialPurchase;

  @override
  State<ExchangeRequestScreen> createState() => _ExchangeRequestScreenState();
}

class _ExchangeRequestScreenState extends State<ExchangeRequestScreen> {
  final _customerController = TextEditingController();
  final _contactController = TextEditingController();
  final _sellerController = TextEditingController();
  final _itemController = TextEditingController();
  final _replacementController = TextEditingController();
  final _referenceController = TextEditingController();
  final _amountController = TextEditingController(text: '0.00');
  final _notesController = TextEditingController();

  DateTime _purchaseDate = DateTime.now();
  String _reason = ExchangeRequestBuilder.reasons.first;
  String _method = ExchangeRequestBuilder.exchangeMethods.first;
  String? _generatedSlip;

  @override
  void initState() {
    super.initState();
    final purchase = widget.initialPurchase;
    if (purchase != null) {
      _sellerController.text = purchase.storeName;
      _itemController.text = purchase.itemName;
      _referenceController.text =
          purchase.isOnline && purchase.orderId.trim().isNotEmpty
              ? purchase.orderId.trim()
              : ReceiptFormatter.receiptNumber(purchase);
      _amountController.text = purchase.totalAmount.toStringAsFixed(2);
      _purchaseDate = purchase.purchaseDate;
    }
  }

  @override
  void dispose() {
    _customerController.dispose();
    _contactController.dispose();
    _sellerController.dispose();
    _itemController.dispose();
    _replacementController.dispose();
    _referenceController.dispose();
    _amountController.dispose();
    _notesController.dispose();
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

  void _generateRequest() {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final slip = ExchangeRequestBuilder.build(
      customerName: _customerController.text,
      contactInfo: _contactController.text,
      sellerName: _sellerController.text,
      originalItem: _itemController.text.trim().isEmpty
          ? '[Product Name]'
          : _itemController.text.trim(),
      requestedReplacement: _replacementController.text,
      invoiceReference: _referenceController.text,
      purchaseDate: _purchaseDate,
      amountPaid: amount,
      reason: _reason,
      method: _method,
      notes: _notesController.text,
    );
    setState(() => _generatedSlip = slip);
  }

  Future<void> _copySlip(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exchange request copied to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Product Exchange Request')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'Prepare a clear exchange request with your original item, preferred replacement, invoice reference, and pickup preference.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _customerController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Your name',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contactController,
            decoration: const InputDecoration(
              labelText: 'Email or phone (optional)',
              prefixIcon: Icon(Icons.contact_mail_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sellerController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Seller / Store',
              prefixIcon: Icon(Icons.store_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _itemController,
            decoration: const InputDecoration(
              labelText: 'Original product',
              prefixIcon: Icon(Icons.shopping_bag_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _replacementController,
            decoration: const InputDecoration(
              labelText: 'Preferred replacement (size / color / model)',
              hintText: 'e.g., Size L, Navy Blue',
              prefixIcon: Icon(Icons.swap_horiz_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _referenceController,
                  decoration: const InputDecoration(
                    labelText: 'Invoice / Order ref',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount paid',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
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
          DropdownButtonFormField<String>(
            initialValue: _reason,
            decoration: const InputDecoration(
              labelText: 'Exchange reason',
              border: OutlineInputBorder(),
            ),
            items: ExchangeRequestBuilder.reasons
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
            initialValue: _method,
            decoration: const InputDecoration(
              labelText: 'Exchange method',
              border: OutlineInputBorder(),
            ),
            items: ExchangeRequestBuilder.exchangeMethods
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
          TextField(
            controller: _notesController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Additional notes (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _generateRequest,
            icon: const Icon(Icons.swap_horiz_outlined),
            label: const Text('Generate exchange request'),
          ),
          if (_generatedSlip != null) ...[
            const SizedBox(height: 18),
            Card(
              color: colors.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Request preview',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _generatedSlip!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => _copySlip(_generatedSlip!),
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Copy exchange request'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
