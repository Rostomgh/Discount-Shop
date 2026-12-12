import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/errors.dart';
import '../../../shared/utils/session_scope.dart';
import '../model/discount_model.dart';
import '../model/discounts_repository.dart';

part 'discounts_state.dart';
part 'discounts_cubit.freezed.dart';

/// The discounts the store gives to members (from the API). App-wide: the
/// profile's pages and the home's products share them.
class DiscountsCubit extends Cubit<DiscountsState>
    with SessionScope<DiscountsState> {
  DiscountsCubit(this._repository) : super(const DiscountsState.initial());

  final DiscountsRepository _repository;

  /// The percentages offered as quick choices.
  static const percents = [5, 10, 15, 20, 25, 30, 40, 50];

  Future<void> load() async {
    if (state is DiscountsLoading) return;
    final session = this.session;
    emit(const DiscountsState.loading());
    try {
      final discounts = await _repository.getDiscounts();
      if (isCurrent(session)) {
        emit(DiscountsState.loaded(discounts: discounts));
      }
    } catch (e) {
      debugPrint('Loading discounts failed: $e');
      if (isCurrent(session)) emit(DiscountsState.error(e));
    }
  }

  /// Loads the discounts again, keeping the shown ones until they arrive
  /// (pull to refresh). Throws if they couldn't be loaded.
  Future<void> refresh() async {
    if (state is! DiscountsLoaded) return load();
    final session = this.session;
    final discounts = await _repository.getDiscounts();
    if (isCurrent(session)) emit(DiscountsState.loaded(discounts: discounts));
  }

  /// Creates a discount from [input], or saves [input] as [discount]'s new
  /// definition. Throws (usually an ApiException) if it couldn't be saved.
  Future<DiscountModel> save(
    DiscountInputModel input, {
    DiscountModel? discount,
  }) async {
    final session = this.session;
    try {
      final saved = discount == null
          ? await _repository.create(input)
          : await _repository.update(discount, input);
      if (isCurrent(session)) _put(saved);
      return saved;
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.conflict) unawaited(_reloadQuietly());
      rethrow;
    }
  }

  /// Pauses [discount] (members can't use it any more) or reactivates it.
  /// Throws if the API refuses, e.g. for a discount not approved yet.
  Future<void> setPaused(DiscountModel discount, bool paused) async {
    final loaded = state;
    if (loaded is! DiscountsLoaded || loaded.busy.contains(discount.id)) {
      return;
    }
    final session = this.session;
    emit(loaded.copyWith(busy: {...loaded.busy, discount.id}));
    try {
      final saved = await _repository.setPaused(discount, paused: paused);
      if (isCurrent(session)) _put(saved);
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.conflict) unawaited(_reloadQuietly());
      rethrow;
    } finally {
      if (state case DiscountsLoaded current when isCurrent(session)) {
        emit(current.copyWith(busy: {...current.busy}..remove(discount.id)));
      }
    }
  }

  /// Puts [discount] in the list in place of its old version, or first.
  void _put(DiscountModel discount) {
    if (isClosed) return;
    if (state case DiscountsLoaded loaded) {
      final known = loaded.discounts.any((d) => d.id == discount.id);
      emit(
        loaded.copyWith(
          discounts: known
              ? [
                  for (final d in loaded.discounts)
                    d.id == discount.id ? discount : d,
                ]
              : [discount, ...loaded.discounts],
        ),
      );
    }
  }

  /// After a conflict (a discount changed elsewhere), so the next change
  /// is sent with its latest version.
  Future<void> _reloadQuietly() async {
    try {
      await refresh();
    } catch (e) {
      debugPrint('Reloading discounts failed: $e');
    }
  }

  /// Forgets the discounts, e.g. on log out. What was still loading is
  /// dropped when it arrives.
  void reset() {
    newSession();
    emit(const DiscountsState.initial());
  }
}
