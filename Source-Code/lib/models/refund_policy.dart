import 'package:material_ui/material_ui.dart';

class RefundPolicyTopic {
  const RefundPolicyTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.details,
    required this.buyerTip,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final String details;
  final String buyerTip;
  final IconData icon;

  static const List<RefundPolicyTopic> coreTopics = <RefundPolicyTopic>[
    RefundPolicyTopic(
      id: 'windows',
      title: 'Return & Refund Windows',
      summary: 'Timeframes within which an item can be returned for a refund.',
      details:
          'Most retailers accept returns within 7 to 30 days of purchase or delivery. Some categories such as electronics have shorter windows, while seasonal purchases may offer extended return dates. Items usually must be unused, in original packaging, and include accessories.',
      buyerTip: 'Note the delivery date on online orders since return windows often start at delivery, not order placement.',
      icon: Icons.schedule_outlined,
    ),
    RefundPolicyTopic(
      id: 'partial_fees',
      title: 'Full vs. Partial Refunds & Fees',
      summary: 'When deductions like restocking or shipping fees may apply.',
      details:
          'A full refund returns the entire purchase price, typically when an item is unused or defective. Partial refunds may apply when original packaging is damaged, accessories are missing, or a seller charges a disclosed restocking fee. Outbound shipping fees are often non-refundable unless the seller made an error.',
      buyerTip: 'Save price breakdowns and notes about discounts or shipping charges in your BuyLog record.',
      icon: Icons.pie_chart_outline,
    ),
    RefundPolicyTopic(
      id: 'methods',
      title: 'Refund Methods & Timelines',
      summary: 'How refunds are issued and how long settlement usually takes.',
      details:
          'Refunds are generally issued back to the original payment method—card, UPI, bank transfer, or cash—though some stores offer exchange or store credit for late or receipt-less returns. Card and bank refunds typically take 3 to 10 business days to post after the return is approved.',
      buyerTip: 'Keep your record open or noted as "Pending Refund" until the credited amount actually appears on your statement.',
      icon: Icons.account_balance_outlined,
    ),
    RefundPolicyTopic(
      id: 'exclusions',
      title: 'Non-Refundable Items',
      summary: 'Goods commonly excluded from standard return policies.',
      details:
          'Perishable foods, custom-made items, opened personal care or hygiene products, gift cards, digital downloads, and final-sale clearance items are frequently non-refundable—unless they arrive defective, unsafe, or materially different from what was advertised.',
      buyerTip: 'Check final-sale and exchange-only terms before paying, and capture them in the purchase notes field.',
      icon: Icons.block_outlined,
    ),
    RefundPolicyTopic(
      id: 'defective',
      title: 'Defective, Damaged & Wrong Items',
      summary: 'Extra protections when goods fail or do not match the order.',
      details:
          'If an item arrives broken, defective, expired, or incorrect, sellers are usually responsible for repair, replacement, or a full refund including return shipping. Documenting damage quickly with photos and reporting within 48 hours speeds up approval.',
      buyerTip: 'Link a warranty record in BuyLog for higher-value items and retain your generated digital receipt.',
      icon: Icons.report_problem_outlined,
    ),
    RefundPolicyTopic(
      id: 'online_cancellations',
      title: 'Online Cancellations & Disputes',
      summary: 'Options for delayed, undelivered, or canceled online orders.',
      details:
          'Online orders can normally be canceled without penalty before dispatch. If a paid order is never delivered or a promised refund never arrives, escalate through the platform grievance desk first, and keep deadlines in mind if requesting a payment provider chargeback.',
      buyerTip: 'Track order ID, platform name, and delivery status in BuyLog so dispute evidence stays organized.',
      icon: Icons.local_shipping_outlined,
    ),
    RefundPolicyTopic(
      id: 'proof',
      title: 'Proof of Purchase Requirements',
      summary: 'Why itemized bills and order IDs matter for every claim.',
      details:
          'Nearly all refund policies require proof of purchase—such as a paper bill, digital invoice, order confirmation ID, or card transaction reference—to confirm the price paid, seller identity, and purchase date. Keeping receipts organized prevents denied claims.',
      buyerTip: 'Use BuyLog’s Receipt Generator and Bill Validity Checker right after buying to confirm key details are present.',
      icon: Icons.receipt_long_outlined,
    ),
  ];
}
