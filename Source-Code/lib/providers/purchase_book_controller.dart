import 'package:flutter/foundation.dart';

import '../models/purchase_record.dart';
import '../services/purchase_storage_service.dart';

class PurchaseBookController extends ChangeNotifier {
  PurchaseBookController({PurchaseStorageService? storageService})
      : _storageService = storageService ?? PurchaseStorageService();

  final PurchaseStorageService _storageService;

  final List<PurchaseRecord> _records = <PurchaseRecord>[];
  bool _isLoading = false;

  List<PurchaseRecord> get records => List<PurchaseRecord>.unmodifiable(_records);
  bool get isLoading => _isLoading;
  int get totalEntries => _records.length;

  int get totalItems =>
      _records.fold<int>(0, (sum, record) => sum + record.quantity);

  double get totalSpent =>
      _records.fold<double>(0, (sum, record) => sum + record.totalAmount);

  double get averagePurchase =>
      _records.isEmpty ? 0 : totalSpent / _records.length;

  List<PurchaseRecord> get onlineRecords =>
      _records.where((record) => record.isOnline).toList();

  int get onlineEntries => onlineRecords.length;

  double get onlineSpent =>
      onlineRecords.fold<double>(0, (sum, record) => sum + record.totalAmount);

  int get pendingOnlineDeliveries =>
      _records.where((record) => record.isPendingDelivery).length;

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

  Future<void> addRecord(PurchaseRecord record) async {
    _records.add(record);
    _records.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
    notifyListeners();
    await _storageService.saveRecords(_records);
  }

  Future<void> updateRecord(PurchaseRecord updated) async {
    final index = _records.indexWhere((record) => record.id == updated.id);
    if (index == -1) {
      return;
    }
    _records[index] = updated;
    _records.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
    notifyListeners();
    await _storageService.saveRecords(_records);
  }

  Future<void> deleteRecord(String id) async {
    _records.removeWhere((record) => record.id == id);
    notifyListeners();
    await _storageService.saveRecords(_records);
  }
}
