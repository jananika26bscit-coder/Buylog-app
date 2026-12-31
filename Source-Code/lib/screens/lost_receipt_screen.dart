import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../utils/lost_receipt_declaration_builder.dart';
import '../utils/receipt_formatter.dart';

class LostReceiptScreen extends StatefulWidget {
  const LostReceiptScreen({super.key, this.initialPurchase});

  final PurchaseRecord? initialPurchase;

  @override
  State<LostReceiptScreen> createState() => _LostReceiptScreenState();
}

class _LostReceiptScreenState extends State<LostReceiptScreen> {
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _sellerController = TextEditingController();
  final _itemController = TextEditingController();
  final _amountController = TextEditingController(text: '0.00');
  final _methodController = TextEditingController(text: 'Card / UPI');
  final _refController = TextEditingController();
  final _circumstanceController = TextEditingController();

  DateTime _purchaseDate = DateTime.now();
  String _purpose = LostReceiptDeclarationBuilder.purposes.first;
  String _alternateProof = LostReceiptDeclarationBuilder.alternateProofs.first;
  String? _generatedDeclaration;

  @override
  void initState() {
    super.initState();
    final purchase = widget.initialPurchase;
    if (purchase != null) {
      _sellerController.text = purchase.storeName;
      _itemController.text = purchase.itemName;
      _amountController.text = purchase.totalAmount.toStringAsFixed(2);
      _refController.text =
          purchase.isOnline && purchase.orderId.trim().isNotEmpty
              ? purchase.orderId.trim()
              : ReceiptFormatter.receiptNumber(purchase);
      _purchaseDate = purchase.purchaseDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _sellerController.dispose();
    _itemController.dispose();
    _amountController.dispose();
    _methodController.dispose();
    _refController.dispose();
    _circumstanceController.dispose();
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

  void _generateDeclaration() {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final text = LostReceiptDeclarationBuilder.build(
      declarantName: _nameController.text,
      contactInfo: _contactController.text,
      sellerName: _sellerController.text,
      itemName: _itemController.text,
      purchaseDate: _purchaseDate,
      amountPaid: amount,
      paymentMethod: _methodController.text.trim().isEmpty
          ? 'Unspecified'
          : _methodController.text.trim(),
      alternateProof: _alternateProof,
      purpose: _purpose,
      lossCircumstance: _circumstanceController.text,
      paymentReference: _refController.text,
    );
    setState(() => _generatedDeclaration = text);
  }

  Future<void> _copyDeclaration(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lost receipt declaration copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Lost Receipt Declaration')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'Generate a formal declaration confirming purchase details when an original receipt is missing or unreadable.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Your full name',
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
              labelText: 'Seller / Store name',
              prefixIcon: Icon(Icons.store_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _itemController,
            decoration: const InputDecoration(
              labelText: 'Purchased item / service',
              prefixIcon: Icon(Icons.shopping_bag_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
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
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _methodController,
                  decoration: const InputDecoration(
                    labelText: 'Payment method',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _refController,
            decoration: const InputDecoration(
              labelText: 'Transaction / Order / Ref ID (optional)',
              prefixIcon: Icon(Icons.tag_outlined),
              border: OutlineInputBorder(),
            ),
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
            initialValue: _alternateProof,
            decoration: const InputDecoration(
              labelText: 'Alternate proof available',
              border: OutlineInputBorder(),
            ),
            items: LostReceiptDeclarationBuilder.alternateProofs
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _alternateProof = value);
              }
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _purpose,
            decoration: const InputDecoration(
              labelText: 'Declaration purpose',
              border: OutlineInputBorder(),
            ),
            items: LostReceiptDeclarationBuilder.purposes
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => _purpose = value);
              }
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _circumstanceController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'How receipt was lost (optional)',
              hintText: 'e.g., Thermal receipt faded or misplaced during move',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _generateDeclaration,
            icon: const Icon(Icons.history_edu_outlined),
            label: const Text('Generate declaration'),
          ),
          if (_generatedDeclaration != null) ...[
            const SizedBox(height: 18),
            Card(
              color: colors.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Declaration preview',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _generatedDeclaration!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => _copyDeclaration(_generatedDeclaration!),
                      icon: const Icon(Icons.copy_outlined),
                      label: const Text('Copy declaration'),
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
