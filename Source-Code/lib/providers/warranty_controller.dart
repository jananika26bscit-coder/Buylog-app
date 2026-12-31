import 'package:flutter/foundation.dart';

import '../models/warranty_record.dart';
import '../services/warranty_storage_service.dart';

class WarrantyController extends ChangeNotifier {
  WarrantyController({WarrantyStorageService? storageService})
      : _storageService = storageService ?? WarrantyStorageService();

  final WarrantyStorageService _storageService;
  final List<WarrantyRecord> _records = <WarrantyRecord>[];
  bool _isLoading = false;

  List<WarrantyRecord> get records => List<WarrantyRecord>.unmodifiable(_records);
  bool get isLoading => _isLoading;

  int activeCount({DateTime? referenceDate}) => _records
      .where((r) => r.status(referenceDate: referenceDate) == WarrantyStatus.active)
      .length;

  int expiringSoonCount({DateTime? referenceDate}) => _records
      .where(
        (r) =>
            r.status(referenceDate: referenceDate) == WarrantyStatus.expiringSoon,
      )
      .length;

  int expiredCount({DateTime? referenceDate}) => _records
      .where((r) => r.status(referenceDate: referenceDate) == WarrantyStatus.expired)
      .length;

  WarrantyRecord? findForPurchase(String purchaseId) {
    if (purchaseId.isEmpty) {
      return null;
    }
    for (final record in _records) {
      if (record.purchaseId == purchaseId) {
        return record;
      }
    }
    return null;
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

  Future<void> addRecord(WarrantyRecord record) async {
    _records.add(record);
    _records.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    notifyListeners();
    await _storageService.saveRecords(_records);
  }

  Future<void> deleteRecord(String id) async {
    _records.removeWhere((record) => record.id == id);
    notifyListeners();
    await _storageService.saveRecords(_records);
  }
}
