import '../models/purchase_record.dart';

class OrderTracker {
  const OrderTracker._();

  static const List<String> deliveryStages = <String>[
    'Ordered',
    'Shipped',
    'Out for Delivery',
    'Delivered',
  ];

  static int stageIndex(String status) {
    final index = deliveryStages.indexOf(status);
    return index >= 0 ? index : 0;
  }

  static double progressForStatus(String status) {
    if (status == 'Returned') {
      return 1.0;
    }
    final index = stageIndex(status);
    return (index + 1) / deliveryStages.length;
  }

  static String? nextStage(String status) {
    final index = deliveryStages.indexOf(status);
    if (index == -1 || index >= deliveryStages.length - 1) {
      return null;
    }
    return deliveryStages[index + 1];
  }

  static int countByStatus(List<PurchaseRecord> orders, String status) {
    return orders.where((order) => order.trackingStatus == status).length;
  }

  static int pendingCount(List<PurchaseRecord> orders) {
    return orders.where((order) => order.isPendingDelivery).length;
  }

  static List<PurchaseRecord> filterOrders(
    List<PurchaseRecord> records, {
    String? statusFilter,
    String query = '',
  }) {
    final normalized = query.trim().toLowerCase();
    return records.where((record) {
      if (!record.isOnline) {
        return false;
      }
      if (statusFilter == 'Pending') {
        if (!record.isPendingDelivery) {
          return false;
        }
      } else if (statusFilter != null &&
          statusFilter != 'All' &&
          record.trackingStatus != statusFilter) {
        return false;
      }

      if (normalized.isEmpty) {
        return true;
      }
      return record.itemName.toLowerCase().contains(normalized) ||
          record.storeName.toLowerCase().contains(normalized) ||
          record.platform.toLowerCase().contains(normalized) ||
          record.orderId.toLowerCase().contains(normalized);
    }).toList()
      ..sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
  }
}
