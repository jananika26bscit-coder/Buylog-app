import 'package:material_ui/material_ui.dart';

class ConsumerRight {
  const ConsumerRight({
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

  static const List<ConsumerRight> coreRights = <ConsumerRight>[
    ConsumerRight(
      id: 'safety',
      title: 'Right to Safety',
      summary: 'Protection against goods or services that pose health or safety risks.',
      details:
          'Products sold to consumers should meet safety standards, carry clear hazard warnings, and be safe for their intended use. Defective or unsafe items can be reported for recall or replacement.',
      recordTip: 'Save the item name, brand, and purchase date to verify recall batches.',
      icon: Icons.verified_user_outlined,
    ),
    ConsumerRight(
      id: 'informed',
      title: 'Right to Be Informed',
      summary: 'Access to accurate pricing, ingredients, quality, and terms before buying.',
      details:
          'Buyers are entitled to clear details on unit price, quantity, taxes, expiry or manufacture dates, warranty coverage, and return conditions so decisions are informed rather than misleading.',
      recordTip: 'Record the exact quantity, unit price, and notes on warranty or return terms.',
      icon: Icons.info_outline,
    ),
    ConsumerRight(
      id: 'choose',
      title: 'Right to Choose',
      summary: 'Freedom to compare and pick from competitive products and sellers.',
      details:
          'Consumers should be able to select goods at fair, competitive prices without forced bundling or deceptive pressure. Transparent pricing history makes comparing stores easier.',
      recordTip: 'Log the store name for each entry so you can compare past prices fairly.',
      icon: Icons.compare_arrows_outlined,
    ),
    ConsumerRight(
      id: 'heard',
      title: 'Right to Be Heard',
      summary: 'Right to raise complaints and receive a fair response from sellers.',
      details:
          'When a product is defective, missing, or mispriced, consumers have the right to voice concerns to the retailer, manufacturer, or consumer grievance channel and expect a timely review.',
      recordTip: 'Include receipt references or issue remarks in the purchase notes field.',
      icon: Icons.record_voice_over_outlined,
    ),
    ConsumerRight(
      id: 'redressal',
      title: 'Right to Seek Redressal',
      summary: 'Fair settlement through repair, replacement, or refund for valid claims.',
      details:
          'If purchased goods do not match what was promised or fail prematurely, consumers may request repair, replacement, or a full or partial refund under applicable warranty and consumer protection rules.',
      recordTip: 'Keep chronological purchase logs ready as supporting proof of date and amount paid.',
      icon: Icons.gavel_outlined,
    ),
    ConsumerRight(
      id: 'education',
      title: 'Right to Consumer Education',
      summary: 'Knowledge to recognize unfair trade practices and protect spending.',
      details:
          'Understanding return windows, hidden fees, warranty claims, and billing accuracy helps buyers avoid disputes and make confident everyday purchases.',
      recordTip: 'Review your record summary regularly to spot unusual charges or repeat issues.',
      icon: Icons.school_outlined,
    ),
    ConsumerRight(
      id: 'billing',
      title: 'Right to Transparent Billing',
      summary: 'Clear, itemized proof of every transaction and amount charged.',
      details:
          'Consumers should receive a clear bill or digital receipt listing the seller, date, item descriptions, quantities, unit prices, discounts, and final total paid.',
      recordTip: 'Double-check that your saved entry total matches the vendor bill immediately after buying.',
      icon: Icons.receipt_long_outlined,
    ),
  ];
}
