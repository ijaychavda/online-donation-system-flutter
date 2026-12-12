import 'package:intl/intl.dart';

class Formatters {
  static final _currency = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  static final _date = DateFormat('dd MMM yyyy');

  static String currency(double value) => _currency.format(value);
  static String date(DateTime date) => _date.format(date);
}
