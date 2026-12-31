import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/payment_controller.dart';
import '../providers/purchase_book_controller.dart';
import '../providers/return_controller.dart';
import '../providers/warranty_controller.dart';
import '../utils/complete_report_builder.dart';
import '../utils/receipt_formatter.dart';

enum _CompleteReportFormat { plainText, markdown, json }

class CompleteReportScreen extends StatefulWidget {
  const CompleteReportScreen({
    super.key,
    required this.purchaseController,
    this.warrantyController,
    this.returnController,
    this.paymentController,
  });

  final PurchaseBookController purchaseController;
  final WarrantyController? warrantyController;
  final ReturnController? returnController;
  final PaymentController? paymentController;

  @override
  State<CompleteReportScreen> createState() => _CompleteReportScreenState();
}

class _CompleteReportScreenState extends State<CompleteReportScreen> {
  _CompleteReportFormat _format = _CompleteReportFormat.plainText;

  String _formatOutput(CompletePurchaseReport report) {
    switch (_format) {
      case _CompleteReportFormat.plainText:
        return report.toPlainText();
      case _CompleteReportFormat.markdown:
        return report.toMarkdown();
      case _CompleteReportFormat.json:
        return report.toJsonString();
    }
  }

  Future<void> _copyReport(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete purchase report copied to clipboard'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final listenables = Listenable.merge([
      widget.purchaseController,
      widget.warrantyController,
      widget.returnController,
      widget.paymentController,
    ]);

    return Scaffold(
      appBar: AppBar(title: const Text('Complete Purchase Report')),
      body: ListenableBuilder(
        listenable: listenables,
        builder: (context, _) {
          final report = CompleteReportBuilder.build(
            purchases: widget.purchaseController.records,
            warranties: widget.warrantyController?.records ?? const [],
            returns: widget.returnController?.records ?? const [],
            payments: widget.paymentController?.records ?? const [],
          );
          final output = _formatOutput(report);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.secondary],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.reportCode,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Net Spend: ${ReceiptFormatter.formatCurrency(report.netSpend)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Gross ${ReceiptFormatter.formatCurrency(report.summary.totalSpent)} • Refunded ${ReceiptFormatter.formatCurrency(report.totalRefunded)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ModuleCountCard(
                      label: 'Purchases',
                      value: '${report.summary.totalEntries}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ModuleCountCard(
                      label: 'Warranties',
                      value: '${report.warranties.length}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ModuleCountCard(
                      label: 'Returns',
                      value: '${report.returns.length}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ModuleCountCard(
                      label: 'Payments',
                      value: '${report.payments.length}',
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
                    selected: _format == _CompleteReportFormat.plainText,
                    onSelected: (_) => setState(
                      () => _format = _CompleteReportFormat.plainText,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Markdown'),
                    selected: _format == _CompleteReportFormat.markdown,
                    onSelected: (_) => setState(
                      () => _format = _CompleteReportFormat.markdown,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('JSON'),
                    selected: _format == _CompleteReportFormat.json,
                    onSelected: (_) => setState(
                      () => _format = _CompleteReportFormat.json,
                    ),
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
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => _copyReport(output),
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copy complete report'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModuleCountCard extends StatelessWidget {
  const _ModuleCountCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
