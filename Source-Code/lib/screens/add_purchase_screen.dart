import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../providers/purchase_book_controller.dart';

class AddPurchaseScreen extends StatefulWidget {
  const AddPurchaseScreen({
    super.key,
    required this.controller,
    required this.onSaved,
  });

  final PurchaseBookController controller;
  final VoidCallback onSaved;

  @override
  State<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends State<AddPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemController = TextEditingController();
  final _storeController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController();
  final _notesController = TextEditingController();
  final _platformController = TextEditingController();
  final _orderIdController = TextEditingController();

  String _selectedCategory = PurchaseRecord.defaultCategories.first;
  DateTime _selectedDate = DateTime.now();
  bool _isOnline = false;
  String _trackingStatus = PurchaseRecord.deliveryStatuses.first;
  bool _isSaving = false;

  double get _previewTotal {
    final qty = int.tryParse(_quantityController.text.trim()) ?? 0;
    final price = double.tryParse(_unitPriceController.text.trim()) ?? 0;
    return qty > 0 && price >= 0 ? qty * price : 0;
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveRecord() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSaving = true);

    final record = PurchaseRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      itemName: _itemController.text.trim(),
      storeName: _storeController.text.trim(),
      category: _selectedCategory,
      quantity: int.parse(_quantityController.text.trim()),
      unitPrice: double.parse(_unitPriceController.text.trim()),
      purchaseDate: _selectedDate,
      notes: _notesController.text.trim(),
      isOnline: _isOnline,
      platform: _isOnline ? _platformController.text.trim() : '',
      orderId: _isOnline ? _orderIdController.text.trim() : '',
      trackingStatus: _isOnline ? _trackingStatus : 'Delivered',
    );

    try {
      await widget.controller.addRecord(record);
      _itemController.clear();
      _storeController.clear();
      _quantityController.text = '1';
      _unitPriceController.clear();
      _notesController.clear();
      _platformController.clear();
      _orderIdController.clear();
      setState(() {
        _selectedCategory = PurchaseRecord.defaultCategories.first;
        _selectedDate = DateTime.now();
        _isOnline = false;
        _trackingStatus = PurchaseRecord.deliveryStatuses.first;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Purchase added to record book')),
        );
        widget.onSaved();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _itemController.dispose();
    _storeController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _notesController.dispose();
    _platformController.dispose();
    _orderIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Purchase Record')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            TextFormField(
              controller: _itemController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Item name',
                hintText: 'e.g., Basmati Rice 5kg',
                prefixIcon: Icon(Icons.shopping_bag_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter the purchased item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _storeController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Store / Vendor',
                hintText: 'e.g., FreshMart',
                prefixIcon: Icon(Icons.store_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter the store or vendor name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
              items: PurchaseRecord.defaultCategories
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter >= 1';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _unitPriceController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Unit price',
                      prefixText: '\$ ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final parsed = double.tryParse((value ?? '').trim());
                      if (parsed == null || parsed < 0) {
                        return 'Enter >= 0';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              color: colors.primaryContainer,
              child: ListTile(
                leading: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: colors.onPrimaryContainer,
                ),
                title: Text(
                  'Calculated total',
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
                trailing: Text(
                  '\$${_previewTotal.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Purchase date: ${_formatDate(_selectedDate)}'),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _isOnline,
                    onChanged: (value) => setState(() => _isOnline = value),
                    title: const Text('Online purchase'),
                    subtitle: const Text(
                      'Track platform, order ID, and delivery status',
                    ),
                    secondary: const Icon(Icons.local_shipping_outlined),
                  ),
                  if (_isOnline)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _platformController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Platform / Website',
                              hintText: 'e.g., Amazon, Flipkart, Brand site',
                              prefixIcon: Icon(Icons.language_outlined),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _orderIdController,
                            decoration: const InputDecoration(
                              labelText: 'Order ID (optional)',
                              hintText: 'e.g., OD-408123',
                              prefixIcon: Icon(Icons.tag_outlined),
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _trackingStatus,
                            decoration: const InputDecoration(
                              labelText: 'Delivery status',
                              prefixIcon: Icon(Icons.track_changes_outlined),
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
                                setState(() => _trackingStatus = value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Receipt reference, brand, or remarks',
                prefixIcon: Icon(Icons.notes_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveRecord,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline),
              label: Text(_isSaving ? 'Saving...' : 'Save to record book'),
            ),
          ],
        ),
      ),
    );
  }
}
