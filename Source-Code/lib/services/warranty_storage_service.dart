import 'package:shared_preferences/shared_preferences.dart';

import '../models/warranty_record.dart';

class WarrantyStorageService {
  static const String _storageKey = 'buylog_warranty_records_v1';

  Future<List<WarrantyRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <WarrantyRecord>[];
    }

    try {
      final records = WarrantyRecord.decodeList(raw);
      records.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
      return records;
    } on FormatException {
      return <WarrantyRecord>[];
    } on TypeError {
      return <WarrantyRecord>[];
    }
  }

  Future<void> saveRecords(List<WarrantyRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = WarrantyRecord.encodeList(records);
    await prefs.setString(_storageKey, encoded);
  }
}
