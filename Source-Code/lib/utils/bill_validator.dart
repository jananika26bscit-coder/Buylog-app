import '../models/purchase_record.dart';
import 'receipt_formatter.dart';

enum BillCheckSeverity { pass, warning, error }

class BillCheckItem {
  const BillCheckItem({
    required this.title,
    required this.message,
    required this.severity,
  });

  final String title;
  final String message;
  final BillCheckSeverity severity;
}

class BillValidationResult {
  const BillValidationResult({
    required this.checks,
    required this.expectedTotal,
    required this.declaredTotal,
  });

  final List<BillCheckItem> checks;
  final double expectedTotal;
  final double declaredTotal;

  int get passedCount =>
      checks.where((c) => c.severity == BillCheckSeverity.pass).length;

  int get warningCount =>
      checks.where((c) => c.severity == BillCheckSeverity.warning).length;

  int get errorCount =>
      checks.where((c) => c.severity == BillCheckSeverity.error).length;

  bool get isValid => errorCount == 0;

  double get difference => declaredTotal - expectedTotal;

  int get score {
    if (checks.isEmpty) {
      return 0;
    }
    final raw = ((passedCount + warningCount * 0.5) / checks.length) * 100;
    return raw.round().clamp(0, 100);
  }

  String get statusLabel {
    if (errorCount > 0) {
      return 'Invalid';
    }
    if (warningCount > 0) {
      return 'Needs Review';
    }
    return 'Valid';
  }
}

class BillValidator {
  const BillValidator._();

  static final RegExp _billNumberPattern = RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9\-/]{2,}$');

  static BillValidationResult validate({
    required String sellerName,
    required String billNumber,
    required DateTime? billDate,
    required int quantity,
    required double unitPrice,
    required double declaredTotal,
    double taxAmount = 0,
    double discountAmount = 0,
    bool isOnline = false,
    String platform = '',
    String orderId = '',
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();
    final checks = <BillCheckItem>[];

    // 1. Seller / Store name
    if (sellerName.trim().isEmpty) {
      checks.add(
        const BillCheckItem(
          title: 'Seller name',
          message: 'Seller or store name is missing from the bill.',
          severity: BillCheckSeverity.error,
        ),
      );
    } else {
      checks.add(
        BillCheckItem(
          title: 'Seller name',
          message: 'Seller identified as "${sellerName.trim()}".',
          severity: BillCheckSeverity.pass,
        ),
      );
    }

    // 2. Bill / Invoice number
    final trimmedBillNo = billNumber.trim();
    if (trimmedBillNo.isEmpty) {
      checks.add(
        const BillCheckItem(
          title: 'Bill / Invoice number',
          message:
              'Missing invoice number. Ask the seller for a numbered bill for warranty or dispute claims.',
          severity: BillCheckSeverity.warning,
        ),
      );
    } else if (!_billNumberPattern.hasMatch(trimmedBillNo)) {
      checks.add(
        BillCheckItem(
          title: 'Bill / Invoice number',
          message:
              'Invoice number "$trimmedBillNo" looks unusually short or contains unexpected characters.',
          severity: BillCheckSeverity.error,
        ),
      );
    } else {
      checks.add(
        BillCheckItem(
          title: 'Bill / Invoice number',
          message: 'Invoice reference "$trimmedBillNo" matches standard format.',
          severity: BillCheckSeverity.pass,
        ),
      );
    }

    // 3. Bill date
    if (billDate == null) {
      checks.add(
        const BillCheckItem(
          title: 'Purchase date',
          message: 'No bill date was provided.',
          severity: BillCheckSeverity.error,
        ),
      );
    } else {
      final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
      final ageDays = now.difference(billDate).inDays;
      if (billDate.isAfter(todayEnd)) {
        checks.add(
          const BillCheckItem(
            title: 'Purchase date',
            message: 'Bill date is in the future. Verify the printed date.',
            severity: BillCheckSeverity.error,
          ),
        );
      } else if (ageDays > 365 * 5) {
        checks.add(
          const BillCheckItem(
            title: 'Purchase date',
            message:
                'Bill is over 5 years old; standard return or warranty windows may have expired.',
            severity: BillCheckSeverity.warning,
          ),
        );
      } else {
        checks.add(
          const BillCheckItem(
            title: 'Purchase date',
            message: 'Bill date is valid and not in the future.',
            severity: BillCheckSeverity.pass,
          ),
        );
      }
    }

    // 4. Quantity and unit price
    if (quantity <= 0 || unitPrice < 0) {
      checks.add(
        const BillCheckItem(
          title: 'Quantity & unit price',
          message: 'Quantity must be at least 1 and unit price cannot be negative.',
          severity: BillCheckSeverity.error,
        ),
      );
    } else if (unitPrice == 0) {
      checks.add(
        const BillCheckItem(
          title: 'Quantity & unit price',
          message: 'Unit price is \$0.00. Confirm whether this item was free or misprinted.',
          severity: BillCheckSeverity.warning,
        ),
      );
    } else {
      checks.add(
        BillCheckItem(
          title: 'Quantity & unit price',
          message: 'Itemized as $quantity × \$${unitPrice.toStringAsFixed(2)}.',
          severity: BillCheckSeverity.pass,
        ),
      );
    }

    // 5. Tax and discount bounds
    final subtotal = (quantity > 0 && unitPrice >= 0) ? quantity * unitPrice : 0.0;
    if (taxAmount < 0 || discountAmount < 0) {
      checks.add(
        const BillCheckItem(
          title: 'Tax & discount',
          message: 'Tax and discount amounts cannot be negative.',
          severity: BillCheckSeverity.error,
        ),
      );
    } else if (discountAmount > subtotal) {
      checks.add(
        const BillCheckItem(
          title: 'Tax & discount',
          message: 'Discount exceeds the item subtotal. Double-check the bill deductions.',
          severity: BillCheckSeverity.warning,
        ),
      );
    } else if (subtotal > 0 && taxAmount > subtotal * 0.5) {
      checks.add(
        const BillCheckItem(
          title: 'Tax & discount',
          message: 'Tax is more than 50% of the subtotal. Verify the applied tax rate.',
          severity: BillCheckSeverity.warning,
        ),
      );
    } else {
      checks.add(
        BillCheckItem(
          title: 'Tax & discount',
          message:
              'Tax (\$${taxAmount.toStringAsFixed(2)}) and discount (\$${discountAmount.toStringAsFixed(2)}) are within normal bounds.',
          severity: BillCheckSeverity.pass,
        ),
      );
    }

    // 6. Total arithmetic
    final expectedTotal = (subtotal - discountAmount + taxAmount).clamp(0.0, double.infinity);
    final diff = (declaredTotal - expectedTotal).abs();
    if (declaredTotal < 0) {
      checks.add(
        const BillCheckItem(
          title: 'Total calculation',
          message: 'Printed total cannot be negative.',
          severity: BillCheckSeverity.error,
        ),
      );
    } else if (diff > 0.02) {
      checks.add(
        BillCheckItem(
          title: 'Total calculation',
          message:
              'Mismatch: expected \$${expectedTotal.toStringAsFixed(2)}, but bill shows \$${declaredTotal.toStringAsFixed(2)} (diff \$${diff.toStringAsFixed(2)}).',
          severity: BillCheckSeverity.error,
        ),
      );
    } else {
      checks.add(
        BillCheckItem(
          title: 'Total calculation',
          message:
              'Printed total (\$${declaredTotal.toStringAsFixed(2)}) matches itemized math.',
          severity: BillCheckSeverity.pass,
        ),
      );
    }

    // 7. Online order metadata
    if (isOnline) {
      if (platform.trim().isEmpty || orderId.trim().isEmpty) {
        checks.add(
          const BillCheckItem(
            title: 'Online order details',
            message:
                'Include both platform and order ID on online bills for easier dispute tracking.',
            severity: BillCheckSeverity.warning,
          ),
        );
      } else {
        checks.add(
          BillCheckItem(
            title: 'Online order details',
            message: 'Online order verified with ${platform.trim()} (#${orderId.trim()}).',
            severity: BillCheckSeverity.pass,
          ),
        );
      }
    }

    return BillValidationResult(
      checks: List<BillCheckItem>.unmodifiable(checks),
      expectedTotal: expectedTotal,
      declaredTotal: declaredTotal,
    );
  }

  static BillValidationResult validateRecord(
    PurchaseRecord record, {
    DateTime? referenceDate,
  }) {
    return validate(
      sellerName: record.storeName,
      billNumber: ReceiptFormatter.receiptNumber(record),
      billDate: record.purchaseDate,
      quantity: record.quantity,
      unitPrice: record.unitPrice,
      declaredTotal: record.totalAmount,
      isOnline: record.isOnline,
      platform: record.platform,
      orderId: record.orderId,
      referenceDate: referenceDate,
    );
  }
}
