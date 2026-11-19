import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../auth/model/auth_repository.dart';
import '../../auth/model/register_model.dart';

part 'register_state.dart';
part 'register_cubit.freezed.dart';

/// Creates the partner's store-app account; the API then emails a code to
/// confirm it.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository) : super(const RegisterState.initial());

  final AuthRepository _repository;

  Future<void> register(RegisterModel data) async {
    if (state is RegisterLoading) return;
    emit(const RegisterState.loading());
    try {
      final challengeId = await _repository.register(data);
      // The partner may have left the screen while the request was running.
      if (isClosed) return;
      emit(RegisterState.success(email: data.email, challengeId: challengeId));
    } catch (e) {
      debugPrint('Registration failed: $e');
      if (!isClosed) emit(RegisterState.failure(e));
    }
  }
}
