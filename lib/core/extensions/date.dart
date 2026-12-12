import 'package:intl/intl.dart';

extension ApiDay on DateTime {
  /// The day as the API writes it: "2026-12-10", in these digits whatever
  /// the app's language.
  String get asApiDay =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}

/// The days [from] to [to] written for [locale]: "Dec 10, 2026" for one
/// day, "Dec 1 – Dec 10, 2026" for several.
String daysLabel(DateTime from, DateTime to, String locale) {
  DateFormat format(DateFormat format) => format..useNativeDigits = false;
  final full = format(DateFormat.yMMMd(locale));
  if (from.year == to.year && from.month == to.month && from.day == to.day) {
    return full.format(from);
  }
  final first = from.year == to.year ? format(DateFormat.MMMd(locale)) : full;
  return '${first.format(from)} – ${full.format(to)}';
}
