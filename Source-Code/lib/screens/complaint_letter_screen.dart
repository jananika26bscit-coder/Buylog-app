import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../utils/complaint_letter_builder.dart';
import '../utils/receipt_formatter.dart';

class ComplaintLetterScreen extends StatefulWidget {
  const ComplaintLetterScreen({super.key, this.initialPurchase});

  final PurchaseRecord? initialPurchase;

  @override
  State<ComplaintLetterScreen> createState() => _ComplaintLetterScreenState();
}

class _ComplaintLetterScreenState extends State<ComplaintLetterScreen> {
  final _customerController = TextEditingController();
  final _contactController = TextEditingController();
  final _sellerController = TextEditingController();
  final _itemController = TextEditingController();
  final _referenceController = TextEditingController();
  final _amountController = TextEditingController(text: '0.00');
  final _detailsController = TextEditingController();

  DateTime _purchaseDate = DateTime.now();
  String _issueType = ComplaintLetterBuilder.issueTypes.first;
  String _resolution = ComplaintLetterBuilder.resolutions.first;
  int _responseDays = 7;
  String? _generatedLetter;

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
    _referenceController.dispose();
    _amountController.dispose();
    _detailsController.dispose();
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

  void _generateLetter() {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final letter = ComplaintLetterBuilder.build(
      customerName: _customerController.text,
      contactInfo: _contactController.text,
      sellerName: _sellerController.text,
      itemName: _itemController.text,
      referenceNumber: _referenceController.text,
      purchaseDate: _purchaseDate,
      amountPaid: amount,
      issueType: _issueType,
      issueDetails: _detailsController.text,
      requestedResolution: _resolution,
      responseDays: _responseDays,
    );
    setState(() => _generatedLetter = letter);
  }

  Future<void> _copyLetter(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complaint letter copied to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Customer Complaint Letter')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'Draft a clear, formal complaint letter using your purchase record and copy it for email or support portals.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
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
              labelText: 'Seller / Company name',
              prefixIcon: Icon(Icons.store_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _itemController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Product / Service name',
              prefixIcon: Icon(Icons.shopping_bag_outlined),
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
            initialValue: _issueType,
            decoration: const InputDecoration(
              labelText: 'Issue category',
              border: OutlineInputBorder(),
            ),
            items: ComplaintLetterBuilder.issueTypes
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _issueType = value);
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _resolution,
            decoration: const InputDecoration(
              labelText: 'Requested resolution',
              border: OutlineInputBorder(),
            ),
            items: ComplaintLetterBuilder.resolutions
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _resolution = value);
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _responseDays,
            decoration: const InputDecoration(
              labelText: 'Response window',
              border: OutlineInputBorder(),
            ),
            items: const <int>[3, 5, 7, 10, 14]
                .map(
                  (days) => DropdownMenuItem<int>(
                    value: days,
                    child: Text('$days business days'),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _responseDays = value);
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _detailsController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Describe what went wrong',
              hintText: 'Include defect details, dates contacted, or missing items',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _generateLetter,
            icon: const Icon(Icons.edit_document),
            label: const Text('Generate complaint letter'),
          ),
          if (_generatedLetter != null) ...[
            const SizedBox(height: 20),
            Card(
              color: colors.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Draft preview',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _generatedLetter!,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => _copyLetter(_generatedLetter!),
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Copy complaint letter'),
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
