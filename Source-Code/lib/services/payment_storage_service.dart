import 'package:shared_preferences/shared_preferences.dart';

import '../models/payment_detail.dart';

class PaymentStorageService {
  static const String _storageKey = 'buylog_payment_details_v1';

  Future<List<PaymentDetail>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <PaymentDetail>[];
    }

    try {
      final records = PaymentDetail.decodeList(raw);
      records.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
      return records;
    } on FormatException {
      return <PaymentDetail>[];
    } on TypeError {
      return <PaymentDetail>[];
    }
  }

  Future<void> saveRecords(List<PaymentDetail> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = PaymentDetail.encodeList(records);
    await prefs.setString(_storageKey, encoded);
  }
}
