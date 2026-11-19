part of 'login_cubit.dart';

@freezed
sealed class LoginState with _$LoginState {
  const factory LoginState.initial() = LoginInitial;
  const factory LoginState.loading() = LoginLoading;

  /// Signed in; the token is saved.
  const factory LoginState.success() = LoginSuccess;

  /// Usually an ApiException.
  const factory LoginState.failure(Object error) = LoginFailure;
}
