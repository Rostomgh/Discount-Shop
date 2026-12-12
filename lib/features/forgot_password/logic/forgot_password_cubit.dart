import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/model/auth_repository.dart';

part 'forgot_password_state.dart';
part 'forgot_password_cubit.freezed.dart';

/// Asks the API to email a code for choosing a new password.
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._repository)
    : super(const ForgotPasswordState.initial());

  final AuthRepository _repository;

  Future<void> sendCode(String email) async {
    if (state is ForgotPasswordLoading) return;
    emit(const ForgotPasswordState.loading());
    try {
      final challengeId = await _repository.forgotPassword(email);
      if (isClosed) return;
      emit(ForgotPasswordState.sent(email: email, challengeId: challengeId));
    } catch (e) {
      debugPrint('Sending the password code failed: $e');
      if (!isClosed) emit(ForgotPasswordState.failure(e));
    }
  }
}
