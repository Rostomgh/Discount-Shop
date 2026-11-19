part of 'confirm_email_cubit.dart';

@freezed
sealed class ConfirmEmailState with _$ConfirmEmailState {
  /// Waiting for the partner to type the code.
  const factory ConfirmEmailState.initial() = ConfirmEmailInitial;
  const factory ConfirmEmailState.verifying() = ConfirmEmailVerifying;

  /// The account is confirmed and the partner is signed in.
  const factory ConfirmEmailState.verified() = ConfirmEmailVerified;
  const factory ConfirmEmailState.resending() = ConfirmEmailResending;

  /// A new code was emailed.
  const factory ConfirmEmailState.codeSent() = ConfirmEmailCodeSent;

  /// Usually an ApiException.
  const factory ConfirmEmailState.failure(Object error) = ConfirmEmailFailure;
}
