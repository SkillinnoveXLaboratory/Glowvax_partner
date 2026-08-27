import 'package:intl/intl.dart';

class Formatters {
  Formatters._();
  static final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
  static final _date = DateFormat('dd MMM yyyy');
  static final _dateTime = DateFormat('dd MMM, hh:mm a');

  static String currency(double v) => _currency.format(v);
  static String date(DateTime v) => _date.format(v);
  static String dateTime(DateTime v) => _dateTime.format(v);
}

class Validators {
  Validators._();
  static String? phone(String? v) {
    if (v == null || v.isEmpty) return 'Enter mobile number';
    if (v.length != 10) return 'Enter valid 10-digit number';
    return null;
  }

  static String? required(String? v, {String field = 'Field'}) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    return null;
  }
}
