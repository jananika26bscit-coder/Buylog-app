import 'package:material_ui/material_ui.dart';

import '../providers/purchase_book_controller.dart';
import '../utils/invoice_organizer.dart';
import '../utils/receipt_formatter.dart';
import 'purchase_receipt_screen.dart';

class CategoryReceiptsScreen extends StatelessWidget {
  const CategoryReceiptsScreen({super.key, required this.controller});

  final PurchaseBookController controller;

  static IconData iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'groceries':
        return Icons.local_grocery_store_outlined;
      case 'electronics':
        return Icons.devices_other_outlined;
      case 'household':
        return Icons.home_outlined;
      case 'clothing':
        return Icons.checkroom_outlined;
      case 'stationery':
        return Icons.edit_note_outlined;
      case 'health':
        return Icons.medical_services_outlined;
      case 'transport':
        return Icons.directions_car_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Receipts by Category')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final folders = InvoiceOrganizer.groupInvoices(
            controller.records,
            groupBy: InvoiceGroupBy.category,
          );
          final grandTotal = controller.totalSpent;

          if (folders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.category_outlined,
                      size: 56,
                      color: colors.primary.withValues(alpha: 0.7),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No categorized receipts yet',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add purchase records and BuyLog will automatically sort your receipts into category folders.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.tertiary],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CATEGORY FOLDERS',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${folders.length} active ${folders.length == 1 ? 'category' : 'categories'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${controller.totalEntries} receipts totaling ${ReceiptFormatter.formatCurrency(grandTotal)}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ...folders.map((folder) {
                final share = grandTotal > 0
                    ? (folder.totalAmount / grandTotal).clamp(0.0, 1.0)
                    : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: Icon(iconForCategory(folder.title)),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              folder.title,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            ReceiptFormatter.formatCurrency(folder.totalAmount),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '${folder.count} ${folder.count == 1 ? 'receipt' : 'receipts'} • ${(share * 100).round()}% of total',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: share,
                              minHeight: 5,
                            ),
                          ),
                        ],
                      ),
                      children: folder.records.map((record) {
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            Icons.receipt_outlined,
                            color: colors.primary,
                          ),
                          title: Text(
                            record.itemName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${record.storeName} • ${ReceiptFormatter.formatDate(record.purchaseDate)}',
                          ),
                          trailing: Text(
                            ReceiptFormatter.formatCurrency(record.totalAmount),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PurchaseReceiptScreen(record: record),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
