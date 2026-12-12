part of 'reset_password_cubit.dart';

@freezed
sealed class ResetPasswordState with _$ResetPasswordState {
  /// Waiting for the code and the new password.
  const factory ResetPasswordState.initial() = ResetPasswordInitial;
  const factory ResetPasswordState.saving() = ResetPasswordSaving;

  /// The password is changed; the partner signs in with it.
  const factory ResetPasswordState.done() = ResetPasswordDone;
  const factory ResetPasswordState.resending() = ResetPasswordResending;

  /// A new code was emailed.
  const factory ResetPasswordState.codeSent() = ResetPasswordCodeSent;

  /// Usually an ApiException.
  const factory ResetPasswordState.failure(Object error) = ResetPasswordFailure;
}
