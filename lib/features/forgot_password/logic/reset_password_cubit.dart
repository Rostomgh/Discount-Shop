import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/model/auth_repository.dart';

part 'reset_password_state.dart';
part 'reset_password_cubit.freezed.dart';

/// Sets a new password with the code the API emailed.
class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(
    this._repository, {
    required this.email,
    required String challengeId,
  }) : _challengeId = challengeId,
       super(const ResetPasswordState.initial());

  final AuthRepository _repository;

  /// Where the code was sent.
  final String email;

  /// Identifies the last code sent; it changes when a new code is sent.
  String _challengeId;

  bool get _busy =>
      state is ResetPasswordSaving || state is ResetPasswordResending;

  Future<void> reset({
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (_busy) return;
    emit(const ResetPasswordState.saving());
    try {
      await _repository.resetPassword(
        challengeId: _challengeId,
        code: code,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      if (!isClosed) emit(const ResetPasswordState.done());
    } catch (e) {
      debugPrint('Changing the password failed: $e');
      if (!isClosed) emit(ResetPasswordState.failure(e));
    }
  }

  /// Emails a new code; the previous one stops working.
  Future<void> resend() async {
    if (_busy) return;
    emit(const ResetPasswordState.resending());
    try {
      _challengeId = await _repository.forgotPassword(email);
      if (!isClosed) emit(const ResetPasswordState.codeSent());
    } catch (e) {
      debugPrint('Sending a new password code failed: $e');
      if (!isClosed) emit(ResetPasswordState.failure(e));
    }
  }
}
