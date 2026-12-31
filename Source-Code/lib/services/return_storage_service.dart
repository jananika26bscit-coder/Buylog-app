import 'package:shared_preferences/shared_preferences.dart';

import '../models/return_record.dart';

class ReturnStorageService {
  static const String _storageKey = 'buylog_return_records_v1';

  Future<List<ReturnRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <ReturnRecord>[];
    }

    try {
      final records = ReturnRecord.decodeList(raw);
      records.sort((a, b) => b.returnDate.compareTo(a.returnDate));
      return records;
    } on FormatException {
      return <ReturnRecord>[];
    } on TypeError {
      return <ReturnRecord>[];
    }
  }

  Future<void> saveRecords(List<ReturnRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = ReturnRecord.encodeList(records);
    await prefs.setString(_storageKey, encoded);
  }
}
