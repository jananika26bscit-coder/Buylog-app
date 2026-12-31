import 'dart:convert';

import '../models/monthly_summary.dart';
import '../models/payment_detail.dart';
import '../models/purchase_record.dart';
import '../models/return_record.dart';
import '../models/warranty_record.dart';
import 'purchase_summary_builder.dart';
import 'receipt_formatter.dart';

class CompletePurchaseReport {
  const CompletePurchaseReport({
    required this.generatedAt,
    required this.purchases,
    required this.warranties,
    required this.returns,
    required this.payments,
    required this.summary,
    required this.monthlySummaries,
    required this.activeWarranties,
    required this.expiringWarranties,
    required this.expiredWarranties,
    required this.openReturns,
    required this.totalRefunded,
    required this.pendingRefundAmount,
    required this.totalPaidLogged,
  });

  final DateTime generatedAt;
  final List<PurchaseRecord> purchases;
  final List<WarrantyRecord> warranties;
  final List<ReturnRecord> returns;
  final List<PaymentDetail> payments;
  final PurchaseSummaryReport summary;
  final List<MonthlyPurchaseSummary> monthlySummaries;
  final int activeWarranties;
  final int expiringWarranties;
  final int expiredWarranties;
  final int openReturns;
  final double totalRefunded;
  final double pendingRefundAmount;
  final double totalPaidLogged;

  double get netSpend =>
      (summary.totalSpent - totalRefunded).clamp(0.0, double.infinity);

  String get reportCode {
    final compact =
        ReceiptFormatter.formatDate(generatedAt).replaceAll('-', '');
    return 'FULL-$compact-${purchases.length.toString().padLeft(3, '0')}';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schema': 'buylog.complete_report.v1',
      'reportCode': reportCode,
      'generatedAt': ReceiptFormatter.formatDate(generatedAt),
      'overview': <String, dynamic>{
        'totalEntries': summary.totalEntries,
        'totalUnits': summary.totalUnits,
        'grossSpend': double.parse(summary.totalSpent.toStringAsFixed(2)),
        'totalRefunded': double.parse(totalRefunded.toStringAsFixed(2)),
        'netSpend': double.parse(netSpend.toStringAsFixed(2)),
        'onlineOrders': summary.onlineCount,
        'inStorePurchases': summary.inStoreCount,
        'activeWarranties': activeWarranties,
        'expiringWarranties': expiringWarranties,
        'expiredWarranties': expiredWarranties,
        'openReturns': openReturns,
        'pendingRefundAmount':
            double.parse(pendingRefundAmount.toStringAsFixed(2)),
        'totalPaidLogged': double.parse(totalPaidLogged.toStringAsFixed(2)),
      },
      'purchases': purchases.map((p) => p.toJson()).toList(),
      'warranties': warranties.map((w) => w.toJson()).toList(),
      'returns': returns.map((r) => r.toJson()).toList(),
      'payments': payments.map((p) => p.toJson()).toList(),
    };
  }

  String toJsonString() {
    return const JsonEncoder.withIndent('  ').convert(toJson());
  }

  String toMarkdown() {
    final buffer = StringBuffer()
      ..writeln('# BuyLog Complete Purchase Record Report')
      ..writeln()
      ..writeln('- **Report ID:** $reportCode')
      ..writeln('- **Generated:** ${ReceiptFormatter.formatDate(generatedAt)}')
      ..writeln()
      ..writeln('## Overview')
      ..writeln('- **Purchases:** ${summary.totalEntries} (${summary.totalUnits} units)')
      ..writeln('- **Gross Spend:** ${ReceiptFormatter.formatCurrency(summary.totalSpent)}')
      ..writeln('- **Refunds Received:** ${ReceiptFormatter.formatCurrency(totalRefunded)}')
      ..writeln('- **Net Spend:** ${ReceiptFormatter.formatCurrency(netSpend)}')
      ..writeln('- **Channel Split:** ${summary.onlineCount} online / ${summary.inStoreCount} in-store')
      ..writeln('- **Warranties:** $activeWarranties active, $expiringWarranties expiring soon, $expiredWarranties expired')
      ..writeln('- **Returns:** $openReturns open (${ReceiptFormatter.formatCurrency(pendingRefundAmount)} pending)')
      ..writeln('- **Payments Logged:** ${payments.length} (${ReceiptFormatter.formatCurrency(totalPaidLogged)} paid)');

    if (monthlySummaries.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('## Monthly Totals')
        ..writeln('| Month | Entries | Total |')
        ..writeln('| --- | ---: | ---: |');
      for (final month in monthlySummaries) {
        buffer.writeln(
          '| ${month.label} | ${month.entryCount} | ${ReceiptFormatter.formatCurrency(month.totalSpent)} |',
        );
      }
    }

    if (purchases.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('## Purchase Ledger')
        ..writeln('| Date | Item | Store | Channel | Total |')
        ..writeln('| --- | --- | --- | --- | ---: |');
      for (final record in purchases) {
        buffer.writeln(
          '| ${ReceiptFormatter.formatDate(record.purchaseDate)} | ${record.itemName} | ${record.storeName} | ${record.isOnline ? 'Online' : 'In-store'} | ${ReceiptFormatter.formatCurrency(record.totalAmount)} |',
        );
      }
    }

    return buffer.toString();
  }

  String toPlainText() {
    final buffer = StringBuffer()
      ..writeln('==========================================')
      ..writeln('   BUYLOG COMPLETE PURCHASE RECORD REPORT')
      ..writeln('==========================================')
      ..writeln('Report ID  : $reportCode')
      ..writeln('Generated  : ${ReceiptFormatter.formatDate(generatedAt)}')
      ..writeln('------------------------------------------')
      ..writeln('FINANCIAL OVERVIEW')
      ..writeln('Entries    : ${summary.totalEntries} (${summary.totalUnits} units)')
      ..writeln('Gross Spend: ${ReceiptFormatter.formatCurrency(summary.totalSpent)}')
      ..writeln('Refunded   : ${ReceiptFormatter.formatCurrency(totalRefunded)}')
      ..writeln('Net Spend  : ${ReceiptFormatter.formatCurrency(netSpend)}')
      ..writeln('Online     : ${summary.onlineCount} (${ReceiptFormatter.formatCurrency(summary.onlineSpent)})')
      ..writeln('In-store   : ${summary.inStoreCount} (${ReceiptFormatter.formatCurrency(summary.inStoreSpent)})')
      ..writeln('------------------------------------------')
      ..writeln('PROTECTION & PAYMENTS')
      ..writeln('Warranties : $activeWarranties active | $expiringWarranties expiring | $expiredWarranties expired')
      ..writeln('Returns    : $openReturns open (${ReceiptFormatter.formatCurrency(pendingRefundAmount)} pending)')
      ..writeln('Payments   : ${payments.length} logged (${ReceiptFormatter.formatCurrency(totalPaidLogged)} paid)');

    if (monthlySummaries.isNotEmpty) {
      buffer
        ..writeln('------------------------------------------')
        ..writeln('MONTHLY TOTALS');
      for (final month in monthlySummaries) {
        buffer.writeln(
          '- ${month.label}: ${ReceiptFormatter.formatCurrency(month.totalSpent)} (${month.entryCount} entries)',
        );
      }
    }

    if (purchases.isNotEmpty) {
      buffer
        ..writeln('------------------------------------------')
        ..writeln('PURCHASE RECORDS');
      for (final r in purchases) {
        buffer.writeln(
          '${ReceiptFormatter.formatDate(r.purchaseDate)} | ${r.itemName} | ${r.storeName} | ${ReceiptFormatter.formatCurrency(r.totalAmount)}',
        );
      }
    }

    buffer
      ..writeln('==========================================')
      ..write('Masked payment references only. Offline-first BuyLog archive.');
    return buffer.toString();
  }
}

class CompleteReportBuilder {
  const CompleteReportBuilder._();

  static CompletePurchaseReport build({
    required List<PurchaseRecord> purchases,
    List<WarrantyRecord> warranties = const <WarrantyRecord>[],
    List<ReturnRecord> returns = const <ReturnRecord>[],
    List<PaymentDetail> payments = const <PaymentDetail>[],
    DateTime? generatedAt,
  }) {
    final now = generatedAt ?? DateTime.now();
    final summary = PurchaseSummaryBuilder.build(purchases);
    final monthly = MonthlyPurchaseSummary.groupByMonth(purchases);

    final activeWarranties = warranties
        .where((w) => w.status(referenceDate: now) == WarrantyStatus.active)
        .length;
    final expiringWarranties = warranties
        .where(
          (w) => w.status(referenceDate: now) == WarrantyStatus.expiringSoon,
        )
        .length;
    final expiredWarranties = warranties
        .where((w) => w.status(referenceDate: now) == WarrantyStatus.expired)
        .length;

    final openReturns = returns.where((r) => r.isOpen).length;
    final totalRefunded = returns
        .where((r) => r.isRefunded)
        .fold<double>(0, (sum, r) => sum + r.refundAmount);
    final pendingRefundAmount = returns
        .where((r) => r.isOpen)
        .fold<double>(0, (sum, r) => sum + r.refundAmount);

    final totalPaidLogged = payments
        .where((p) => p.status == 'Paid')
        .fold<double>(0, (sum, p) => sum + p.amount);

    return CompletePurchaseReport(
      generatedAt: now,
      purchases: List<PurchaseRecord>.unmodifiable(purchases),
      warranties: List<WarrantyRecord>.unmodifiable(warranties),
      returns: List<ReturnRecord>.unmodifiable(returns),
      payments: List<PaymentDetail>.unmodifiable(payments),
      summary: summary,
      monthlySummaries: monthly,
      activeWarranties: activeWarranties,
      expiringWarranties: expiringWarranties,
      expiredWarranties: expiredWarranties,
      openReturns: openReturns,
      totalRefunded: totalRefunded,
      pendingRefundAmount: pendingRefundAmount,
      totalPaidLogged: totalPaidLogged,
    );
  }
}
