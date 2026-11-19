import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/model/auth_repository.dart';

part 'confirm_email_state.dart';
part 'confirm_email_cubit.freezed.dart';

/// Confirms a new account with the 6-digit code the API emailed; the
/// partner is then signed in.
class ConfirmEmailCubit extends Cubit<ConfirmEmailState> {
  ConfirmEmailCubit(
    this._repository, {
    required this.email,
    required String challengeId,
  }) : _challengeId = challengeId,
       super(const ConfirmEmailState.initial());

  final AuthRepository _repository;

  /// Where the code was sent.
  final String email;

  /// Identifies the last code sent; it changes when a new code is sent.
  String _challengeId;

  bool get _busy =>
      state is ConfirmEmailVerifying || state is ConfirmEmailResending;

  Future<void> verify(String code) async {
    if (_busy) return;
    emit(const ConfirmEmailState.verifying());
    try {
      await _repository.verifyEmail(challengeId: _challengeId, code: code);
      if (!isClosed) emit(const ConfirmEmailState.verified());
    } catch (e) {
      debugPrint('Confirming the email failed: $e');
      if (!isClosed) emit(ConfirmEmailState.failure(e));
    }
  }

  /// Emails a new code; the previous one stops working.
  Future<void> resend() async {
    if (_busy) return;
    emit(const ConfirmEmailState.resending());
    try {
      _challengeId = await _repository.resendCode(email);
      if (!isClosed) emit(const ConfirmEmailState.codeSent());
    } catch (e) {
      debugPrint('Sending a new code failed: $e');
      if (!isClosed) emit(ConfirmEmailState.failure(e));
    }
  }
}
