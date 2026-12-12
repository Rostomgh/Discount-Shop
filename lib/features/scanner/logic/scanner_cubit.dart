import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/constant/constant.dart';

part 'scanner_state.dart';
part 'scanner_cubit.freezed.dart';

/// The member card being checked on the scanner tab. The member and their
/// discounts are shown by the member_validation feature.
class ScannerCubit extends Cubit<ScannerState> {
  ScannerCubit() : super(const ScannerState.scanning());

  static final _digits = RegExp(r'^[0-9]+$');
  // Exactly that many digits, not part of a longer number.
  static final _cardCodeInside = RegExp(
    '(?<![0-9])[0-9]{${AppConstants.cardCodeLength}}(?![0-9])',
  );

  /// The 20 digits of [raw] (a scanned value or typed text) when it's a
  /// member card's code: the card number then its code of the moment.
  /// Spaces and dashes are ignored; a value with more around it (e.g. a
  /// link) gives its 20 digits. Null for anything else.
  static String? cardCode(String raw) {
    final compact = raw.replaceAll(RegExp(r'[\s-]'), '');
    if (compact.length == AppConstants.cardCodeLength &&
        _digits.hasMatch(compact)) {
      return compact;
    }
    return _cardCodeInside.firstMatch(raw)?.group(0);
  }

  /// A code seen by the camera, or digits typed in manual entry ([scanned]
  /// false). Returns false when it isn't a member card. Ignored while a
  /// card is already shown, since the camera keeps sending the same code.
  bool cardFound(String raw, {bool scanned = true}) {
    final code = cardCode(raw);
    if (code == null) return false;
    if (state is ScannerScanning) {
      emit(ScannerState.found(code: code, scanned: scanned));
    }
    return true;
  }

  void scanAgain() => emit(const ScannerState.scanning());

  /// "09428133990112345678" → "0942 8133 9901 1234 5678". Other codes are
  /// returned unchanged.
  static String formatCode(String code) {
    if (!RegExp(r'^\d+$').hasMatch(code)) return code;
    final groups = [
      for (var i = 0; i < code.length; i += 4)
        code.substring(i, i + 4 > code.length ? code.length : i + 4),
    ];
    return groups.join(' ');
  }
}
