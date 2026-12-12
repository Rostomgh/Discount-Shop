import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/functions.dart';
import '../model/support_repository.dart';
import '../model/support_request_model.dart';

part 'new_support_request_state.dart';
part 'new_support_request_cubit.freezed.dart';

/// Sends a message to the support team. Created for each visit of the
/// form.
class NewSupportRequestCubit extends Cubit<NewSupportRequestState> {
  NewSupportRequestCubit(this._repository)
    : super(const NewSupportRequestState.initial());

  final SupportRepository _repository;

  /// The last message sent and its key: sending the same one again (after a
  /// lost answer) reuses the key, so the team gets it only once.
  SupportRequestInputModel? _last;
  String? _key;

  Future<void> send(SupportRequestInputModel request) async {
    if (state is NewSupportRequestSending) return;
    final key = request == _last
        ? _key ?? newIdempotencyKey()
        : newIdempotencyKey();
    _last = request;
    _key = key;
    emit(const NewSupportRequestState.sending());
    try {
      final sent = await _repository.send(request, idempotencyKey: key);
      if (!isClosed) emit(NewSupportRequestState.sent(sent));
    } catch (e) {
      debugPrint('Sending the support message failed: $e');
      if (!isClosed) emit(NewSupportRequestState.failure(e));
    }
  }
}
