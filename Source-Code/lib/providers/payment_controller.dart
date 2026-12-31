import 'package:flutter/foundation.dart';

import '../models/payment_detail.dart';
import '../services/payment_storage_service.dart';

class PaymentController extends ChangeNotifier {
  PaymentController({PaymentStorageService? storageService})
      : _storageService = storageService ?? PaymentStorageService();

  final PaymentStorageService _storageService;
  final List<PaymentDetail> _records = <PaymentDetail>[];
  bool _isLoading = false;

  List<PaymentDetail> get records => List<PaymentDetail>.unmodifiable(_records);
  bool get isLoading => _isLoading;

  double get totalPaid => _records
      .where((r) => r.status == 'Paid')
      .fold<double>(0, (sum, r) => sum + r.amount);

  int get pendingCount => _records.where((r) => r.status == 'Pending').length;

  Map<String, double> get methodBreakdown {
    final breakdown = <String, double>{};
    for (final record in _records.where((r) => r.status == 'Paid')) {
      breakdown[record.method] = (breakdown[record.method] ?? 0) + record.amount;
    }
    return breakdown;
  }

  Future<void> loadRecords() async {
    _isLoading = true;
    notifyListeners();
    try {
      final loaded = await _storageService.loadRecords();
      _records
        ..clear()
        ..addAll(loaded);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRecord(PaymentDetail record) async {
    _records.add(record);
    _records.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
    notifyListeners();
    await _storageService.saveRecords(_records);
  }

  Future<void> deleteRecord(String id) async {
    _records.removeWhere((record) => record.id == id);
    notifyListeners();
    await _storageService.saveRecords(_records);
  }
}
