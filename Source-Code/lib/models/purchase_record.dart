import 'dart:convert';

class PurchaseRecord {
  const PurchaseRecord({
    required this.id,
    required this.itemName,
    required this.storeName,
    required this.category,
    required this.quantity,
    required this.unitPrice,
    required this.purchaseDate,
    this.notes = '',
    this.isOnline = false,
    this.platform = '',
    this.orderId = '',
    this.trackingStatus = 'Ordered',
  });

  final String id;
  final String itemName;
  final String storeName;
  final String category;
  final int quantity;
  final double unitPrice;
  final DateTime purchaseDate;
  final String notes;
  final bool isOnline;
  final String platform;
  final String orderId;
  final String trackingStatus;

  double get totalAmount => quantity * unitPrice;

  bool get isPendingDelivery =>
      isOnline && trackingStatus != 'Delivered' && trackingStatus != 'Returned';

  static const List<String> deliveryStatuses = <String>[
    'Ordered',
    'Shipped',
    'Out for Delivery',
    'Delivered',
    'Returned',
  ];

  static const List<String> defaultCategories = <String>[
    'Groceries',
    'Electronics',
    'Household',
    'Clothing',
    'Stationery',
    'Health',
    'Transport',
    'Other',
  ];

  PurchaseRecord copyWith({
    String? id,
    String? itemName,
    String? storeName,
    String? category,
    int? quantity,
    double? unitPrice,
    DateTime? purchaseDate,
    String? notes,
    bool? isOnline,
    String? platform,
    String? orderId,
    String? trackingStatus,
  }) {
    return PurchaseRecord(
      id: id ?? this.id,
      itemName: itemName ?? this.itemName,
      storeName: storeName ?? this.storeName,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      notes: notes ?? this.notes,
      isOnline: isOnline ?? this.isOnline,
      platform: platform ?? this.platform,
      orderId: orderId ?? this.orderId,
      trackingStatus: trackingStatus ?? this.trackingStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'itemName': itemName,
      'storeName': storeName,
      'category': category,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'purchaseDate': purchaseDate.toIso8601String(),
      'notes': notes,
      'isOnline': isOnline,
      'platform': platform,
      'orderId': orderId,
      'trackingStatus': trackingStatus,
    };
  }

  factory PurchaseRecord.fromJson(Map<String, dynamic> json) {
    return PurchaseRecord(
      id: json['id'] as String,
      itemName: json['itemName'] as String,
      storeName: json['storeName'] as String,
      category: json['category'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      purchaseDate: DateTime.parse(json['purchaseDate'] as String),
      notes: (json['notes'] as String?) ?? '',
      isOnline: (json['isOnline'] as bool?) ?? false,
      platform: (json['platform'] as String?) ?? '',
      orderId: (json['orderId'] as String?) ?? '',
      trackingStatus: (json['trackingStatus'] as String?) ?? 'Ordered',
    );
  }

  static String encodeList(List<PurchaseRecord> records) {
    final payload = records.map((record) => record.toJson()).toList();
    return jsonEncode(payload);
  }

  static List<PurchaseRecord> decodeList(String source) {
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .map((entry) => PurchaseRecord.fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
