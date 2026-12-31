import 'package:flutter/foundation.dart';

import '../models/return_record.dart';
import '../services/return_storage_service.dart';

class ReturnController extends ChangeNotifier {
  ReturnController({ReturnStorageService? storageService})
      : _storageService = storageService ?? ReturnStorageService();

  final ReturnStorageService _storageService;
  final List<ReturnRecord> _records = <ReturnRecord>[];
  bool _isLoading = false;

  List<ReturnRecord> get records => List<ReturnRecord>.unmodifiable(_records);
  bool get isLoading => _isLoading;

  int get openCount => _records.where((r) => r.isOpen).length;

  double get totalRefunded => _records
      .where((r) => r.isRefunded)
      .fold<double>(0, (sum, r) => sum + r.refundAmount);

  double get pendingRefundAmount => _records
      .where((r) => r.isOpen)
      .fold<double>(0, (sum, r) => sum + r.refundAmount);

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

  Future<void> addRecord(ReturnRecord record) async {
    _records.add(record);
    _records.sort((a, b) => b.returnDate.compareTo(a.returnDate));
    notifyListeners();
    await _storageService.saveRecords(_records);
  }

  Future<void> updateRecord(ReturnRecord updated) async {
    final index = _records.indexWhere((r) => r.id == updated.id);
    if (index == -1) {
      return;
    }
    _records[index] = updated;
    _records.sort((a, b) => b.returnDate.compareTo(a.returnDate));
    notifyListeners();
    await _storageService.saveRecords(_records);
  }

  Future<void> deleteRecord(String id) async {
    _records.removeWhere((record) => record.id == id);
    notifyListeners();
    await _storageService.saveRecords(_records);
  }
}
