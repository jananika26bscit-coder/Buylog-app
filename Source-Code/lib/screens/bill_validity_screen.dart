import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../utils/bill_validator.dart';
import '../utils/receipt_formatter.dart';

class BillValidityScreen extends StatefulWidget {
  const BillValidityScreen({super.key, this.initialRecord});

  final PurchaseRecord? initialRecord;

  @override
  State<BillValidityScreen> createState() => _BillValidityScreenState();
}

class _BillValidityScreenState extends State<BillValidityScreen> {
  final _sellerController = TextEditingController();
  final _billNumberController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController();
  final _taxController = TextEditingController(text: '0');
  final _discountController = TextEditingController(text: '0');
  final _declaredTotalController = TextEditingController();
  final _platformController = TextEditingController();
  final _orderIdController = TextEditingController();

  DateTime _billDate = DateTime.now();
  bool _isOnline = false;
  BillValidationResult? _result;

  @override
  void initState() {
    super.initState();
    final record = widget.initialRecord;
    if (record != null) {
      _sellerController.text = record.storeName;
      _billNumberController.text = ReceiptFormatter.receiptNumber(record);
      _quantityController.text = '${record.quantity}';
      _unitPriceController.text = record.unitPrice.toStringAsFixed(2);
      _declaredTotalController.text = record.totalAmount.toStringAsFixed(2);
      _billDate = record.purchaseDate;
      _isOnline = record.isOnline;
      _platformController.text = record.platform;
      _orderIdController.text = record.orderId;
      _result = BillValidator.validateRecord(record);
    }
  }

  @override
  void dispose() {
    _sellerController.dispose();
    _billNumberController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _taxController.dispose();
    _discountController.dispose();
    _declaredTotalController.dispose();
    _platformController.dispose();
    _orderIdController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _billDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _billDate = picked);
    }
  }

  void _runCheck() {
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text.trim()) ?? -1;
    final tax = double.tryParse(_taxController.text.trim()) ?? 0;
    final discount = double.tryParse(_discountController.text.trim()) ?? 0;
    final declaredTotal =
        double.tryParse(_declaredTotalController.text.trim()) ?? -1;

    setState(() {
      _result = BillValidator.validate(
        sellerName: _sellerController.text,
        billNumber: _billNumberController.text,
        billDate: _billDate,
        quantity: quantity,
        unitPrice: unitPrice,
        taxAmount: tax,
        discountAmount: discount,
        declaredTotal: declaredTotal,
        isOnline: _isOnline,
        platform: _platformController.text,
        orderId: _orderIdController.text,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Bill Validity Checker')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'Verify whether a purchase bill has complete seller details, valid dates, invoice formatting, and accurate totals.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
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
            controller: _billNumberController,
            decoration: const InputDecoration(
              labelText: 'Bill / Invoice number',
              hintText: 'e.g., INV-2026-0042',
              prefixIcon: Icon(Icons.confirmation_number_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text('Bill date: ${ReceiptFormatter.formatDate(_billDate)}'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _unitPriceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Unit price',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _taxController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Tax (optional)',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _discountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Discount (optional)',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _declaredTotalController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Printed bill total',
              prefixText: '\$ ',
              prefixIcon: Icon(Icons.receipt_long_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _isOnline,
            onChanged: (value) => setState(() => _isOnline = value),
            title: const Text('Online purchase bill'),
            subtitle: const Text('Verify platform and order ID too'),
          ),
          if (_isOnline) ...[
            TextField(
              controller: _platformController,
              decoration: const InputDecoration(
                labelText: 'Platform',
                prefixIcon: Icon(Icons.language_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _orderIdController,
              decoration: const InputDecoration(
                labelText: 'Order ID',
                prefixIcon: Icon(Icons.tag_outlined),
                border: OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _runCheck,
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Check bill validity'),
          ),
          if (_result != null) ...[
            const SizedBox(height: 20),
            _ValidationReportCard(result: _result!),
          ],
        ],
      ),
    );
  }
}

class _ValidationReportCard extends StatelessWidget {
  const _ValidationReportCard({required this.result});

  final BillValidationResult result;

  Color _severityColor(ColorScheme colors, BillCheckSeverity severity) {
    switch (severity) {
      case BillCheckSeverity.pass:
        return colors.primary;
      case BillCheckSeverity.warning:
        return colors.tertiary;
      case BillCheckSeverity.error:
        return colors.error;
    }
  }

  IconData _severityIcon(BillCheckSeverity severity) {
    switch (severity) {
      case BillCheckSeverity.pass:
        return Icons.check_circle_outline;
      case BillCheckSeverity.warning:
        return Icons.warning_amber_outlined;
      case BillCheckSeverity.error:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bannerColor = result.errorCount > 0
        ? colors.errorContainer
        : result.warningCount > 0
            ? colors.tertiaryContainer
            : colors.primaryContainer;
    final onBannerColor = result.errorCount > 0
        ? colors.onErrorContainer
        : result.warningCount > 0
            ? colors.onTertiaryContainer
            : colors.onPrimaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: bannerColor,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Result: ${result.statusLabel} (${result.score}/100)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onBannerColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.passedCount} passed • ${result.warningCount} warnings • ${result.errorCount} errors',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: onBannerColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Expected total: ${ReceiptFormatter.formatCurrency(result.expectedTotal)} • Printed: ${ReceiptFormatter.formatCurrency(result.declaredTotal)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: onBannerColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        ...result.checks.map(
          (item) => Card(
            child: ListTile(
              leading: Icon(
                _severityIcon(item.severity),
                color: _severityColor(colors, item.severity),
              ),
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(item.message),
            ),
          ),
        ),
      ],
    );
  }
}
