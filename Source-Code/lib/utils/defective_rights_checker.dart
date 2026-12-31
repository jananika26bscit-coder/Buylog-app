enum DefectType {
  manufacturingDefect,
  safetyHazard,
  damagedOnDelivery,
  missingParts,
  notAsAdvertised,
  stoppedWorkingEarly,
}

class DefectRightAdvice {
  const DefectRightAdvice({
    required this.title,
    required this.guidance,
    required this.priority,
  });

  final String title;
  final String guidance;
  final String priority;
}

class DefectRightsAssessment {
  const DefectRightsAssessment({
    required this.headline,
    required this.claimStrength,
    required this.remedies,
    required this.nextSteps,
  });

  final String headline;
  final String claimStrength;
  final List<DefectRightAdvice> remedies;
  final List<String> nextSteps;
}

class DefectiveRightsChecker {
  const DefectiveRightsChecker._();

  static String defectLabel(DefectType type) {
    switch (type) {
      case DefectType.manufacturingDefect:
        return 'Manufacturing Defect';
      case DefectType.safetyHazard:
        return 'Safety Hazard / Injury Risk';
      case DefectType.damagedOnDelivery:
        return 'Damaged on Delivery';
      case DefectType.missingParts:
        return 'Missing Parts / Accessories';
      case DefectType.notAsAdvertised:
        return 'Not as Advertised';
      case DefectType.stoppedWorkingEarly:
        return 'Stopped Working Early';
    }
  }

  static DefectRightsAssessment evaluate({
    required DefectType defectType,
    required int daysSincePurchase,
    required bool hasReceipt,
    required bool inWarranty,
    required bool isOnline,
    required bool sellerRefused,
  }) {
    final remedies = <DefectRightAdvice>[];
    final nextSteps = <String>[];

    if (defectType == DefectType.safetyHazard) {
      remedies.add(
        const DefectRightAdvice(
          title: 'Right to Safety & Recall Protection',
          guidance:
              'Stop using the product immediately. Unsafe goods may qualify for full refund, replacement, recall reporting, and product liability review regardless of return window.',
          priority: 'Urgent',
        ),
      );
      nextSteps.add('Stop using the item and photograph any hazard or label.');
    }

    if (daysSincePurchase <= 30) {
      remedies.add(
        const DefectRightAdvice(
          title: 'Prompt Return, Replacement, or Full Refund',
          guidance:
              'Within 30 days of purchase/delivery, most consumer rules and retailer policies support a direct replacement or full refund for defective or mismatched items.',
          priority: 'High',
        ),
      );
    } else if (inWarranty) {
      remedies.add(
        const DefectRightAdvice(
          title: 'Warranty Repair or Replacement Right',
          guidance:
              'Your item is within warranty coverage. Request free repair, replacement, or refund if repeated repairs fail to resolve the defect.',
          priority: 'High',
        ),
      );
    } else {
      remedies.add(
        const DefectRightAdvice(
          title: 'Implied Quality / Statutory Remedy Check',
          guidance:
              'Even outside a standard return window or warranty, local consumer laws may cover inherent manufacturing defects within a reasonable durability period.',
          priority: 'Standard',
        ),
      );
    }

    if (defectType == DefectType.notAsAdvertised) {
      remedies.add(
        const DefectRightAdvice(
          title: 'Protection Against Misrepresentation',
          guidance:
              'Goods must match their listing, label, and promised specifications. Keep screenshots or product packaging showing the discrepancy.',
          priority: 'High',
        ),
      );
    }

    if (isOnline) {
      remedies.add(
        const DefectRightAdvice(
          title: 'E-Commerce Grievance Officer Escalation',
          guidance:
              'Online marketplaces must provide a grievance contact and track order disputes. Reference your Order ID and delivery date in every message.',
          priority: 'Recommended',
        ),
      );
    }

    if (!hasReceipt) {
      nextSteps.add(
        'Gather alternate proof of purchase (bank/UPI statement, order email, or loyalty account entry).',
      );
    } else {
      nextSteps.add(
        'Attach your saved BuyLog digital receipt and invoice number to your claim.',
      );
    }

    if (defectType == DefectType.damagedOnDelivery ||
        defectType == DefectType.missingParts) {
      nextSteps.add(
        'Photograph the outer box, inner packaging, and item condition immediately.',
      );
    }

    if (sellerRefused) {
      remedies.add(
        const DefectRightAdvice(
          title: 'Right to Seek External Redressal',
          guidance:
              'If the seller refuses a valid defect claim, send a formal written complaint letter with a response deadline, then escalate to your consumer helpline, payment chargeback desk, or consumer tribunal.',
          priority: 'Urgent',
        ),
      );
      nextSteps.add(
        'Send a formal Complaint Letter giving 7 business days for a written reply.',
      );
      nextSteps.add(
        'Escalate to your national consumer grievance portal or dispute resolution forum if unresolved.',
      );
    } else {
      nextSteps.add(
        'Contact the seller or manufacturer in writing so you have a dated record.',
      );
    }

    late final String claimStrength;
    if (defectType == DefectType.safetyHazard ||
        (hasReceipt && (daysSincePurchase <= 30 || inWarranty))) {
      claimStrength = 'Strong';
    } else if (hasReceipt || inWarranty || daysSincePurchase <= 90) {
      claimStrength = 'Moderate';
    } else {
      claimStrength = 'Needs Evidence';
    }

    final headline = sellerRefused
        ? 'Escalation options available'
        : claimStrength == 'Strong'
            ? 'Strong basis for a remedy claim'
            : 'Review applicable defect remedies';

    return DefectRightsAssessment(
      headline: headline,
      claimStrength: claimStrength,
      remedies: List<DefectRightAdvice>.unmodifiable(remedies),
      nextSteps: List<String>.unmodifiable(nextSteps),
    );
  }
}
