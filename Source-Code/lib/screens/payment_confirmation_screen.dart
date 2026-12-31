import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/payment_detail.dart';
import '../utils/receipt_formatter.dart';

class PaymentConfirmationScreen extends StatelessWidget {
  const PaymentConfirmationScreen({super.key, required this.payment});

  final PaymentDetail payment;

  Future<void> _copyText(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment confirmation copied')),
      );
    }
  }

  void _showPlainTextDialog(BuildContext context, String text) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Payment Confirmation Slip'),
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
                await _copyText(dialogContext, text);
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

  IconData _statusIcon() {
    switch (payment.status) {
      case 'Paid':
        return Icons.check_circle;
      case 'Pending':
        return Icons.hourglass_top_outlined;
      case 'Refunded':
        return Icons.replay_outlined;
      default:
        return Icons.error_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final confirmationText = payment.buildConfirmationText();
    final isFailed = payment.status == 'Failed';
    final bannerBg = isFailed
        ? colors.errorContainer
        : payment.isConfirmed
            ? colors.primaryContainer
            : colors.tertiaryContainer;
    final bannerFg = isFailed
        ? colors.onErrorContainer
        : payment.isConfirmed
            ? colors.onPrimaryContainer
            : colors.onTertiaryContainer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Confirmation'),
        actions: [
          IconButton(
            tooltip: 'View plain-text slip',
            icon: const Icon(Icons.text_snippet_outlined),
            onPressed: () => _showPlainTextDialog(context, confirmationText),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            color: bannerBg,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Icon(_statusIcon(), size: 48, color: bannerFg),
                  const SizedBox(height: 10),
                  Text(
                    payment.confirmationHeading,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: bannerFg,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ReceiptFormatter.formatCurrency(payment.amount),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: bannerFg,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    payment.confirmationCode,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: bannerFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ConfirmRow(label: 'Confirmation No', value: payment.confirmationCode),
                  _ConfirmRow(label: 'Payment ID', value: payment.paymentCode),
                  _ConfirmRow(
                    label: 'Payment Date',
                    value: ReceiptFormatter.formatDate(payment.paymentDate),
                  ),
                  _ConfirmRow(label: 'Status', value: payment.status),
                  const Divider(height: 22),
                  _ConfirmRow(label: 'Item', value: payment.itemName),
                  _ConfirmRow(label: 'Method', value: payment.method),
                  if (payment.provider.trim().isNotEmpty)
                    _ConfirmRow(label: 'Provider', value: payment.provider.trim()),
                  if (payment.maskedReference.trim().isNotEmpty)
                    _ConfirmRow(
                      label: 'Reference',
                      value: payment.maskedReference.trim(),
                    ),
                  if (payment.transactionId.trim().isNotEmpty)
                    _ConfirmRow(
                      label: 'Txn / UTR ID',
                      value: payment.transactionId.trim(),
                    ),
                  if (payment.notes.trim().isNotEmpty) ...[
                    const Divider(height: 22),
                    Text(
                      'Notes',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(payment.notes.trim(), style: theme.textTheme.bodySmall),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Note: This is a self-logged BuyLog confirmation for personal record keeping. Always retain your bank or merchant confirmation message for formal disputes.',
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
            onPressed: () => _copyText(context, confirmationText),
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy confirmation'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _showPlainTextDialog(context, confirmationText),
            icon: const Icon(Icons.text_snippet_outlined),
            label: const Text('Preview plain-text slip'),
          ),
        ],
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  const _ConfirmRow({required this.label, required this.value});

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
            width: 120,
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
