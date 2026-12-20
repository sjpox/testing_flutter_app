import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _dateTime = DateFormat.yMMMd().add_jm();

  static String dateTime(DateTime value) => _dateTime.format(value);

  /// Formats a stock delta with an explicit sign, e.g. `+5` or `-2`.
  static String signed(int value) => value > 0 ? '+$value' : '$value';
}
