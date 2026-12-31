import 'package:shared_preferences/shared_preferences.dart';

import '../models/purchase_record.dart';

class PurchaseStorageService {
  static const String _storageKey = 'buylog_purchase_records_v1';

  Future<List<PurchaseRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <PurchaseRecord>[];
    }

    try {
      final records = PurchaseRecord.decodeList(raw);
      records.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
      return records;
    } on FormatException {
      return <PurchaseRecord>[];
    } on TypeError {
      return <PurchaseRecord>[];
    }
  }

  Future<void> saveRecords(List<PurchaseRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = PurchaseRecord.encodeList(records);
    await prefs.setString(_storageKey, encoded);
  }
}
