import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../utils/digital_invoice_formatter.dart';
import '../utils/receipt_formatter.dart';

enum _InvoiceFormat { plainText, markdown, json }

class DigitalInvoiceScreen extends StatefulWidget {
  const DigitalInvoiceScreen({super.key, this.initialPurchase});

  final PurchaseRecord? initialPurchase;

  @override
  State<DigitalInvoiceScreen> createState() => _DigitalInvoiceScreenState();
}

class _DigitalInvoiceScreenState extends State<DigitalInvoiceScreen> {
  final _sellerController = TextEditingController();
  final _sellerContactController = TextEditingController();
  final _buyerController = TextEditingController(text: 'Customer');
  final _itemController = TextEditingController();
  final _qtyController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController(text: '0.00');
  final _taxController = TextEditingController(text: '0');
  final _discountController = TextEditingController(text: '0');
  final _orderRefController = TextEditingController();
  final _paymentMethodController = TextEditingController(text: 'UPI / Card');
  final _notesController = TextEditingController();

  DateTime _issueDate = DateTime.now();
  _InvoiceFormat _format = _InvoiceFormat.plainText;

  @override
  void initState() {
    super.initState();
    final purchase = widget.initialPurchase;
    if (purchase != null) {
      _sellerController.text = purchase.storeName;
      _itemController.text = purchase.itemName;
      _qtyController.text = '${purchase.quantity}';
      _unitPriceController.text = purchase.unitPrice.toStringAsFixed(2);
      _orderRefController.text = purchase.orderId;
      _notesController.text = purchase.notes;
      _issueDate = purchase.purchaseDate;
    }
  }

  @override
  void dispose() {
    _sellerController.dispose();
    _sellerContactController.dispose();
    _buyerController.dispose();
    _itemController.dispose();
    _qtyController.dispose();
    _unitPriceController.dispose();
    _taxController.dispose();
    _discountController.dispose();
    _orderRefController.dispose();
    _paymentMethodController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DigitalInvoice _buildInvoice() {
    final qty = (int.tryParse(_qtyController.text.trim()) ?? 1).clamp(1, 99999);
    final unitPrice = (double.tryParse(_unitPriceController.text.trim()) ?? 0)
        .clamp(0.0, double.infinity);
    final taxRate = (double.tryParse(_taxController.text.trim()) ?? 0)
        .clamp(0.0, 100.0);
    final discount = (double.tryParse(_discountController.text.trim()) ?? 0)
        .clamp(0.0, double.infinity);
    final idSeed = widget.initialPurchase?.id ??
        '${_issueDate.millisecondsSinceEpoch}';

    return DigitalInvoice(
      invoiceNumber: DigitalInvoiceFormatter.invoiceNumberFromId(
        idSeed,
        _issueDate,
      ),
      issueDate: _issueDate,
      sellerName: _sellerController.text.trim().isEmpty
          ? '[Seller Name]'
          : _sellerController.text.trim(),
      sellerContact: _sellerContactController.text.trim(),
      buyerName: _buyerController.text.trim().isEmpty
          ? 'Customer'
          : _buyerController.text.trim(),
      items: <InvoiceLineItem>[
        InvoiceLineItem(
          description: _itemController.text.trim().isEmpty
              ? '[Item Description]'
              : _itemController.text.trim(),
          quantity: qty,
          unitPrice: unitPrice,
        ),
      ],
      taxRatePercent: taxRate,
      discountAmount: discount,
      paymentMethod: _paymentMethodController.text.trim().isEmpty
          ? 'Unspecified'
          : _paymentMethodController.text.trim(),
      orderReference: _orderRefController.text.trim(),
      notes: _notesController.text.trim(),
    );
  }

  String _formattedOutput(DigitalInvoice invoice) {
    switch (_format) {
      case _InvoiceFormat.plainText:
        return invoice.toPlainText();
      case _InvoiceFormat.markdown:
        return invoice.toMarkdown();
      case _InvoiceFormat.json:
        return invoice.toJsonString();
    }
  }

  Future<void> _copyOutput(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digital invoice copied to clipboard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final invoice = _buildInvoice();
    final output = _formattedOutput(invoice);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Invoice Format'),
        actions: [
          IconButton(
            tooltip: 'Copy formatted invoice',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => _copyOutput(output),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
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
                        invoice.invoiceNumber,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ReceiptFormatter.formatDate(invoice.issueDate),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    ReceiptFormatter.formatCurrency(invoice.grandTotal),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sellerController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Seller / Business name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _sellerContactController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Seller GST / email / phone (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _buyerController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Buyer name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _itemController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Item description',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Qty',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _unitPriceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Unit price',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _taxController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Tax %',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _discountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Discount',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _paymentMethodController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Payment method',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _orderRefController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Order ref',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Plain Text'),
                selected: _format == _InvoiceFormat.plainText,
                onSelected: (_) =>
                    setState(() => _format = _InvoiceFormat.plainText),
              ),
              ChoiceChip(
                label: const Text('Markdown'),
                selected: _format == _InvoiceFormat.markdown,
                onSelected: (_) =>
                    setState(() => _format = _InvoiceFormat.markdown),
              ),
              ChoiceChip(
                label: const Text('JSON'),
                selected: _format == _InvoiceFormat.json,
                onSelected: (_) =>
                    setState(() => _format = _InvoiceFormat.json),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            color: colors.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SelectableText(
                output,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _copyOutput(output),
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy formatted invoice'),
          ),
        ],
      ),
    );
  }
}
