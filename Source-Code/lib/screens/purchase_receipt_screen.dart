import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../utils/receipt_formatter.dart';
import 'bill_validity_screen.dart';
import 'complaint_letter_screen.dart';
import 'digital_invoice_screen.dart';
import 'exchange_request_screen.dart';
import 'invoice_detail_screen.dart';
import 'lost_receipt_screen.dart';
import 'payment_details_screen.dart';
import 'return_record_screen.dart';
import 'warranty_record_screen.dart';

class PurchaseReceiptScreen extends StatelessWidget {
  const PurchaseReceiptScreen({super.key, required this.record});

  final PurchaseRecord record;

  Future<void> _copyReceipt(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt copied to clipboard')),
      );
    }
  }

  void _showPlainTextDialog(BuildContext context, String text) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Plain-Text Receipt'),
          content: SingleChildScrollView(
            child: SelectableText(
              text,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () async {
                await _copyReceipt(dialogContext, text);
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              icon: const Icon(Icons.copy_outlined),
              label: const Text('Copy'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final receiptNo = ReceiptFormatter.receiptNumber(record);
    final plainText = ReceiptFormatter.buildPlainText(record);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Receipt'),
        actions: [
          IconButton(
            tooltip: 'View plain text',
            onPressed: () => _showPlainTextDialog(context, plainText),
            icon: const Icon(Icons.text_snippet_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'BUYLOG RECEIPT',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Digital Purchase Record Book',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  _ReceiptRow(label: 'Receipt No', value: receiptNo),
                  _ReceiptRow(
                    label: 'Date',
                    value: ReceiptFormatter.formatDate(record.purchaseDate),
                  ),
                  _ReceiptRow(label: 'Store / Vendor', value: record.storeName),
                  _ReceiptRow(
                    label: 'Channel',
                    value: record.isOnline ? 'Online' : 'In-store',
                  ),
                  if (record.isOnline && record.platform.trim().isNotEmpty)
                    _ReceiptRow(
                      label: 'Platform',
                      value: record.platform.trim(),
                    ),
                  if (record.isOnline && record.orderId.trim().isNotEmpty)
                    _ReceiptRow(
                      label: 'Order ID',
                      value: record.orderId.trim(),
                    ),
                  if (record.isOnline)
                    _ReceiptRow(
                      label: 'Status',
                      value: record.trackingStatus,
                    ),
                  _ReceiptRow(label: 'Category', value: record.category),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    record.itemName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ReceiptRow(label: 'Quantity', value: '${record.quantity}'),
                  _ReceiptRow(
                    label: 'Unit Price',
                    value: ReceiptFormatter.formatCurrency(record.unitPrice),
                  ),
                  const SizedBox(height: 12),
                  const Divider(thickness: 1.5),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TOTAL PAID',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        ReceiptFormatter.formatCurrency(record.totalAmount),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (record.notes.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notes',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            record.notes.trim(),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    'Keep this digital receipt as proof of purchase for warranty checks, returns, and consumer redressal claims.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _copyReceipt(context, plainText),
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy receipt text'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _showPlainTextDialog(context, plainText),
            icon: const Icon(Icons.text_snippet_outlined),
            label: const Text('Preview plain-text receipt'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => InvoiceDetailScreen(record: record),
                ),
              );
            },
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Inspect invoice details'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BillValidityScreen(initialRecord: record),
                ),
              );
            },
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Check bill validity'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      WarrantyRecordScreen(initialPurchase: record),
                ),
              );
            },
            icon: const Icon(Icons.workspace_premium_outlined),
            label: const Text('Generate warranty record'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ReturnRecordScreen(initialPurchase: record),
                ),
              );
            },
            icon: const Icon(Icons.assignment_return_outlined),
            label: const Text('Create return record'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      PaymentDetailsScreen(initialPurchase: record),
                ),
              );
            },
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Store payment details'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ComplaintLetterScreen(initialPurchase: record),
                ),
              );
            },
            icon: const Icon(Icons.edit_document),
            label: const Text('Draft complaint letter'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ExchangeRequestScreen(initialPurchase: record),
                ),
              );
            },
            icon: const Icon(Icons.swap_horiz_outlined),
            label: const Text('Create exchange request'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LostReceiptScreen(initialPurchase: record),
                ),
              );
            },
            icon: const Icon(Icons.history_edu_outlined),
            label: const Text('Lost receipt declaration'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      DigitalInvoiceScreen(initialPurchase: record),
                ),
              );
            },
            icon: const Icon(Icons.article_outlined),
            label: const Text('Digital invoice format'),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
