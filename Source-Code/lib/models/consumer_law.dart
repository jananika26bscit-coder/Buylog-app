import 'package:material_ui/material_ui.dart';

class ConsumerLawTopic {
  const ConsumerLawTopic({
    required this.id,
    required this.title,
    required this.summary,
    required this.details,
    required this.recordTip,
    required this.icon,
  });

  final String id;
  final String title;
  final String summary;
  final String details;
  final String recordTip;
  final IconData icon;

  static const List<ConsumerLawTopic> coreTopics = <ConsumerLawTopic>[
    ConsumerLawTopic(
      id: 'statutory_rights',
      title: 'Core Consumer Protection Statutes',
      summary: 'Laws establishing buyer safety, fair pricing, and redressal.',
      details:
          'Most countries enforce a central consumer protection law—such as the Consumer Protection Act, FTC Act rules, or EU Consumer Rights directives—that safeguards buyers against unsafe products, deceptive sales, and unfair contract terms.',
      recordTip: 'Retain complete purchase logs so you can prove a valid buyer-seller transaction.',
      icon: Icons.balance_outlined,
    ),
    ConsumerLawTopic(
      id: 'product_liability',
      title: 'Product Liability Rules',
      summary: 'Accountability when defective goods cause injury or loss.',
      details:
          'Under product liability principles, manufacturers, importers, and sellers may be held responsible for harm caused by manufacturing defects, design flaws, or missing safety warnings—even when no extended warranty was purchased.',
      recordTip: 'Record brand, serial number, and seller details in BuyLog Warranty Records.',
      icon: Icons.health_and_safety_outlined,
    ),
    ConsumerLawTopic(
      id: 'unfair_practices',
      title: 'Unfair Trade & False Advertising',
      summary: 'Prohibitions against misleading claims, bait pricing, or hidden fees.',
      details:
          'Sellers are legally prohibited from advertising false discounts, concealing mandatory charges, refusing itemized bills, substituting inferior goods, or pressuring buyers with fabricated urgency claims.',
      recordTip: 'Save price quotes and check your final bill in Bill Validity Checker.',
      icon: Icons.gpp_maybe_outlined,
    ),
    ConsumerLawTopic(
      id: 'ecommerce_rules',
      title: 'E-Commerce & Distance Selling',
      summary: 'Special protections for online and marketplace purchases.',
      details:
          'Online platforms are typically required to display clear seller identity, total price including taxes and shipping, country of origin, estimated delivery dates, cancellation rules, and a designated grievance officer contact.',
      recordTip: 'Log platform, order ID, and delivery status for every online order.',
      icon: Icons.language_outlined,
    ),
    ConsumerLawTopic(
      id: 'implied_warranties',
      title: 'Implied Warranty & Quality Standards',
      summary: 'Baseline legal expectation that goods work as promised.',
      details:
          'Beyond written brand warranties, many jurisdictions recognize an implied warranty that goods are fit for their ordinary purpose, match their description, and meet reasonable durability expectations.',
      recordTip: 'Track warranty start and expiry dates alongside your digital receipt.',
      icon: Icons.verified_outlined,
    ),
    ConsumerLawTopic(
      id: 'dispute_tiers',
      title: 'Grievance & Dispute Resolution Tiers',
      summary: 'Structured paths from seller support to consumer tribunals.',
      details:
          'Start with the seller or marketplace grievance desk. If unresolved within the stated window, buyers can escalate to national consumer helplines, ombudsman schemes, mediation centers, or district/small-claims consumer courts.',
      recordTip: 'Use Complaint Letter Builder and keep dated copies of every notice sent.',
      icon: Icons.account_balance_outlined,
    ),
    ConsumerLawTopic(
      id: 'billing_privacy',
      title: 'Billing Transparency & Data Privacy',
      summary: 'Protection of purchase receipts and personal payment data.',
      details:
          'Consumers have the right to receive an accurate invoice or digital receipt without unreasonable fees. Modern privacy laws also restrict how sellers store, share, or sell personal and payment information.',
      recordTip: 'Store only masked card references and transaction IDs—never CVVs or full numbers.',
      icon: Icons.privacy_tip_outlined,
    ),
  ];
}
