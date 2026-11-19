part of 'scanner_cubit.dart';

@freezed
sealed class ScannerState with _$ScannerState {
  /// The camera is looking for a member's code.
  const factory ScannerState.scanning() = ScannerScanning;

  /// A card's 20 digits were scanned ([scanned]) or typed; detection is
  /// ignored until [ScannerCubit.scanAgain].
  const factory ScannerState.found({
    required String code,
    @Default(true) bool scanned,
  }) = ScannerFound;
}
