import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/functions.dart';
import '../../profile/model/business_category_model.dart';
import '../model/become_partner_repository.dart';
import '../model/store_application_model.dart';

part 'become_partner_state.dart';
part 'become_partner_cubit.freezed.dart';

/// Sends the business application ("Open my own store"). Created for each
/// visit of the form.
class BecomePartnerCubit extends Cubit<BecomePartnerState> {
  BecomePartnerCubit(this._repository)
    : super(const BecomePartnerState.initial());

  final BecomePartnerRepository _repository;

  /// The last application sent that got no answer, and its key: sending the
  /// same details again reuses it, so the API makes only one application.
  ({String key, String request})? _pending;

  Future<void> send(ApplicationInputModel application) async {
    if (state is BecomePartnerSending) return;
    final request = jsonEncode(application.toJson());
    final key = _pending?.request == request
        ? _pending!.key
        : newIdempotencyKey();
    _pending = (key: key, request: request);
    emit(const BecomePartnerState.sending());
    try {
      final sent = await _repository.apply(application, idempotencyKey: key);
      _pending = null;
      if (!isClosed) emit(BecomePartnerState.sent(sent));
    } catch (e) {
      debugPrint('Sending the application failed: $e');
      if (!isClosed) emit(BecomePartnerState.failure(e));
    }
  }

  /// The categories a store can choose from. Throws if they couldn't be
  /// loaded.
  Future<List<BusinessCategoryModel>> categories() =>
      _repository.businessCategories();
}
