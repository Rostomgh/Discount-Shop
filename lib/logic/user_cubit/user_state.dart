part of 'user_cubit.dart';

@freezed
sealed class UserState with _$UserState {
  const factory UserState.initial() = UserInitial;
  const factory UserState.loading() = UserLoading;
  const factory UserState.loaded(UserModel user) = UserLoaded;

  /// The session is gone: the partner logged out ([error] is null), or the
  /// server refused the saved token ([error] says why).
  const factory UserState.signedOut([ApiException? error]) = UserSignedOut;

  /// Usually no connection; the session is kept.
  const factory UserState.error(Object error) = UserError;
}
