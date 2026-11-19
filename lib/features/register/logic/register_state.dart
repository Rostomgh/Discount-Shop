part of 'register_cubit.dart';

@freezed
sealed class RegisterState with _$RegisterState {
  const factory RegisterState.initial() = RegisterInitial;
  const factory RegisterState.loading() = RegisterLoading;

  /// The account exists; [challengeId] identifies the code emailed to
  /// [email].
  const factory RegisterState.success({
    required String email,
    required String challengeId,
  }) = RegisterSuccess;

  /// Usually an ApiException.
  const factory RegisterState.failure(Object error) = RegisterFailure;
}
