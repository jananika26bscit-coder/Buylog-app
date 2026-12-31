import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/purchase_record.dart';
import '../utils/invoice_inspector.dart';
import '../utils/receipt_formatter.dart';
import 'bill_validity_screen.dart';
import 'payment_details_screen.dart';
import 'return_record_screen.dart';
import 'warranty_record_screen.dart';

class InvoiceDetailScreen extends StatelessWidget {
  const InvoiceDetailScreen({
    super.key,
    required this.record,
    this.hasWarrantyLink = false,
    this.hasReturnLink = false,
    this.hasPaymentLink = false,
  });

  final PurchaseRecord record;
  final bool hasWarrantyLink;
  final bool hasReturnLink;
  final bool hasPaymentLink;

  Future<void> _copyReport(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invoice inspection report copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final report = InvoiceInspector.inspect(
      record,
      hasWarrantyLink: hasWarrantyLink,
      hasReturnLink: hasReturnLink,
      hasPaymentLink: hasPaymentLink,
    );
    final plainText = report.buildPlainText();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice Details'),
        actions: [
          IconButton(
            tooltip: 'Copy inspection report',
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => _copyReport(context, plainText),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            color: report.missingCount == 0
                ? colors.primaryContainer
                : colors.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.invoiceNumber,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: report.missingCount == 0
                          ? colors.onPrimaryContainer
                          : colors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Status: ${report.readinessLabel} (${report.completenessPercent}%)',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: report.missingCount == 0
                          ? colors.onPrimaryContainer
                          : colors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${report.completedCount} of ${report.fields.length} details checked • Total: ${ReceiptFormatter.formatCurrency(report.expectedTotal)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: report.missingCount == 0
                          ? colors.onPrimaryContainer
                          : colors.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (report.completenessPercent / 100).clamp(0.0, 1.0),
                      minHeight: 7,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Field-by-field check',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...report.fields.map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: Icon(
                    field.isComplete
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
                    color: field.isComplete ? colors.primary : colors.tertiary,
                  ),
                  title: Text(
                    field.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(
                        field.value,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!field.isComplete && field.hint.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          field.hint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Linked records',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: Icon(
                          report.hasWarrantyLink
                              ? Icons.check_circle_outline
                              : Icons.radio_button_unchecked,
                          size: 16,
                        ),
                        label: const Text('Warranty'),
                      ),
                      Chip(
                        avatar: Icon(
                          report.hasReturnLink
                              ? Icons.check_circle_outline
                              : Icons.radio_button_unchecked,
                          size: 16,
                        ),
                        label: const Text('Return'),
                      ),
                      Chip(
                        avatar: Icon(
                          report.hasPaymentLink
                              ? Icons.check_circle_outline
                              : Icons.radio_button_unchecked,
                          size: 16,
                        ),
                        label: const Text('Payment'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _copyReport(context, plainText),
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy inspection report'),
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
            label: const Text('Run bill validity check'),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.workspace_premium_outlined, size: 18),
                label: const Text('Warranty'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          WarrantyRecordScreen(initialPurchase: record),
                    ),
                  );
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.assignment_return_outlined, size: 18),
                label: const Text('Return'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ReturnRecordScreen(initialPurchase: record),
                    ),
                  );
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.payments_outlined, size: 18),
                label: const Text('Payment'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PaymentDetailsScreen(initialPurchase: record),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
