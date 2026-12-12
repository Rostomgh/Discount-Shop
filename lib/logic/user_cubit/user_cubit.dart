import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../features/auth/model/auth_repository.dart';
import '../../features/auth/model/user_model.dart';
import '../../shared/utils/errors.dart';

part 'user_state.dart';
part 'user_cubit.freezed.dart';

/// The signed-in partner's account (GET auth/me), shared by every screen
/// that shows it. Loading it also checks that the saved session still works;
/// NavigationScreen opens the login when the state becomes [UserSignedOut].
class UserCubit extends Cubit<UserState> {
  UserCubit(this._repository) : super(const UserState.initial());

  final AuthRepository _repository;

  Future<void> load() async {
    if (state is UserLoading) return;
    emit(const UserState.loading());
    try {
      final user = await _repository.me();
      if (!isClosed) emit(UserState.loaded(user));
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.unauthorized ||
          e.type == ApiErrorType.forbidden) {
        // The token expired or was revoked, or the account was suspended:
        // the saved session is useless, the partner has to sign in again.
        debugPrint('The saved session was refused: $e');
        await _repository.logout();
        if (!isClosed) emit(UserState.signedOut(e));
      } else {
        _failed(e);
      }
    } catch (e) {
      _failed(e);
    }
  }

  /// Usually no connection: the session is kept, the screens offer a retry.
  void _failed(Object error) {
    debugPrint('Loading the account failed: $error');
    if (!isClosed) emit(UserState.error(error));
  }

  /// Logs out: forgets the token here and revokes it on the server.
  Future<void> signOut() async {
    await _repository.logout();
    if (!isClosed) emit(const UserState.signedOut());
  }

  /// Forgets the account, once the login is shown.
  void reset() => emit(const UserState.initial());
}
