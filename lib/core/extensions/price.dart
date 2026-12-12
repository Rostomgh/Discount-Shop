import 'bidi.dart';

final _nonBreakingSpace = String.fromCharCode(0xA0);

/// The API counts money in centimes ("minor" units): 150000 is 1 500 DA.
extension MinorUnits on int {
  /// 150000 -> 1500.0 (dinars).
  double get fromMinor => this / 100;
}

/// 1500.5 (dinars) -> 150050 (centimes), as the API expects.
int toMinor(num dinars) => (dinars * 100).round();

/// "1 500,5" or "1500.5" -> 1500.5; null if it isn't a number.
double? parseAmount(String text) =>
    double.tryParse(text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));

extension PriceFormat on num {
  /// 3150.4 -> "3 150", kept in order inside Arabic text. Add the currency
  /// after it.
  String get asPrice => _format(this < 0 ? '-' : '');

  /// Like [asPrice] with a sign in front: "+450", "-18 500".
  String get asSignedPrice => _format(this < 0 ? '-' : '+');

  String _format(String sign) {
    final digits = round().abs().toString();
    final grouped = StringBuffer(sign);
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        grouped.write(_nonBreakingSpace);
      }
      grouped.write(digits[i]);
    }
    return grouped.toString().ltrIsolated;
  }
}
