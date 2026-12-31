import 'package:material_ui/material_ui.dart';

import '../providers/purchase_book_controller.dart';
import '../utils/invoice_organizer.dart';
import '../utils/receipt_formatter.dart';
import 'invoice_detail_screen.dart';
import 'purchase_receipt_screen.dart';

class InvoiceOrganizerScreen extends StatefulWidget {
  const InvoiceOrganizerScreen({super.key, required this.controller});

  final PurchaseBookController controller;

  @override
  State<InvoiceOrganizerScreen> createState() => _InvoiceOrganizerScreenState();
}

class _InvoiceOrganizerScreenState extends State<InvoiceOrganizerScreen> {
  final _searchController = TextEditingController();
  InvoiceGroupBy _groupBy = InvoiceGroupBy.category;
  InvoiceSortBy _sortBy = InvoiceSortBy.newestFirst;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _folderIcon(InvoiceGroupBy groupBy) {
    switch (groupBy) {
      case InvoiceGroupBy.category:
        return Icons.folder_outlined;
      case InvoiceGroupBy.store:
        return Icons.store_outlined;
      case InvoiceGroupBy.month:
        return Icons.calendar_month_outlined;
      case InvoiceGroupBy.channel:
        return Icons.shopping_cart_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Invoices'),
        actions: [
          PopupMenuButton<InvoiceSortBy>(
            tooltip: 'Sort invoices',
            icon: const Icon(Icons.sort),
            initialValue: _sortBy,
            onSelected: (value) => setState(() => _sortBy = value),
            itemBuilder: (context) => InvoiceSortBy.values
                .map(
                  (sortOption) => PopupMenuItem<InvoiceSortBy>(
                    value: sortOption,
                    child: Text(InvoiceOrganizer.sortLabel(sortOption)),
                  ),
                )
                .toList(),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final filtered = InvoiceOrganizer.filterAndSort(
            widget.controller.records,
            query: _searchController.text,
            sortBy: _sortBy,
          );
          final folders = InvoiceOrganizer.groupInvoices(
            filtered,
            groupBy: _groupBy,
          );

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search item, store, order ID, or invoice #',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: InvoiceGroupBy.values.map((option) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(InvoiceOrganizer.groupLabel(option)),
                          selected: _groupBy == option,
                          onSelected: (_) => setState(() => _groupBy = option),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filtered.length} ${filtered.length == 1 ? 'invoice' : 'invoices'} in ${folders.length} ${folders.length == 1 ? 'folder' : 'folders'}',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    Text(
                      InvoiceOrganizer.sortLabel(_sortBy),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: folders.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            widget.controller.records.isEmpty
                                ? 'Add purchases to automatically organize your shopping invoices.'
                                : 'No invoices match your search.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: folders.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final folder = folders[index];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                backgroundColor: colors.primaryContainer,
                                foregroundColor: colors.onPrimaryContainer,
                                child: Icon(_folderIcon(_groupBy)),
                              ),
                              title: Text(
                                folder.title,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(
                                '${folder.count} ${folder.count == 1 ? 'invoice' : 'invoices'}',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                              trailing: Text(
                                ReceiptFormatter.formatCurrency(
                                  folder.totalAmount,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              children: folder.records.map((record) {
                                final invoiceNo =
                                    ReceiptFormatter.receiptNumber(record);
                                return ListTile(
                                  dense: true,
                                  leading: Icon(
                                    record.isOnline
                                        ? Icons.local_shipping_outlined
                                        : Icons.receipt_outlined,
                                    color: colors.primary,
                                  ),
                                  title: Text(
                                    record.itemName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '$invoiceNo • ${record.storeName} • ${ReceiptFormatter.formatDate(record.purchaseDate)}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        ReceiptFormatter.formatCurrency(
                                          record.totalAmount,
                                        ),
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Inspect invoice details',
                                        icon: const Icon(
                                          Icons.fact_check_outlined,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  InvoiceDetailScreen(
                                                record: record,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => PurchaseReceiptScreen(
                                          record: record,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
