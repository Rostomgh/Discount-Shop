part of 'forgot_password_cubit.dart';

@freezed
sealed class ForgotPasswordState with _$ForgotPasswordState {
  const factory ForgotPasswordState.initial() = ForgotPasswordInitial;
  const factory ForgotPasswordState.loading() = ForgotPasswordLoading;

  /// [challengeId] identifies the code emailed to [email] (if it has an
  /// account).
  const factory ForgotPasswordState.sent({
    required String email,
    required String challengeId,
  }) = ForgotPasswordSent;

  /// Usually an ApiException.
  const factory ForgotPasswordState.failure(Object error) =
      ForgotPasswordFailure;
}
