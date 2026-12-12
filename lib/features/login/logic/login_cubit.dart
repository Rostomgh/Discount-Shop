import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/model/auth_repository.dart';

part 'login_state.dart';
part 'login_cubit.freezed.dart';

/// Signs the partner in with their email and password.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._repository) : super(const LoginState.initial());

  final AuthRepository _repository;

  Future<void> login({
    required String email,
    required String password,
    required bool remember,
  }) async {
    if (state is LoginLoading) return;
    emit(const LoginState.loading());
    try {
      await _repository.login(
        email: email,
        password: password,
        remember: remember,
      );
      if (!isClosed) emit(const LoginState.success());
    } catch (e) {
      debugPrint('Login failed: $e');
      if (!isClosed) emit(LoginState.failure(e));
    }
  }

  /// Emails a new code to confirm [email] and returns the code's id, for an
  /// account whose email was never confirmed (it can't sign in before). The
  /// API answers the same for any other email but sends nothing, so nobody
  /// can tell which accounts exist. Throws (usually an ApiException) if it
  /// couldn't be asked.
  Future<String> newConfirmationCode(String email) =>
      _repository.resendCode(email);
}
