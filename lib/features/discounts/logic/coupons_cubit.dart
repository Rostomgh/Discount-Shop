import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/errors.dart';
import '../../../shared/utils/functions.dart';
import '../model/discount_model.dart';
import '../model/discounts_repository.dart';

part 'coupons_state.dart';
part 'coupons_cubit.freezed.dart';

/// The coupon codes of one [discount], page after page. Created for each
/// visit of the coupons page.
class CouponsCubit extends Cubit<CouponsState> {
  CouponsCubit(this._repository, {required this.discount})
    : super(const CouponsState.initial());

  final DiscountsRepository _repository;
  final DiscountModel discount;

  /// The last request to make codes that got no answer, kept so sending it
  /// again doesn't make the codes twice.
  ({String key, String request})? _pending;

  Future<void> load() async {
    emit(const CouponsState.loading());
    try {
      final page = await _repository.getCoupons(discount.id);
      if (isClosed) return;
      emit(
        CouponsState.loaded(
          coupons: page.items,
          page: page.page,
          hasMore: page.hasMore,
          total: page.total,
        ),
      );
    } catch (e) {
      debugPrint('Loading coupons failed: $e');
      if (!isClosed) emit(CouponsState.error(e));
    }
  }

  /// Loads the next page, when there is one.
  Future<void> loadMore() async {
    final loaded = state;
    if (loaded is! CouponsLoaded || !loaded.hasMore || loaded.loadingMore) {
      return;
    }
    emit(loaded.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final next = await _repository.getCoupons(
        discount.id,
        page: loaded.page + 1,
      );
      if (state case CouponsLoaded current when !isClosed) {
        final known = {for (final c in current.coupons) c.id};
        emit(
          current.copyWith(
            coupons: [
              ...current.coupons,
              ...next.items.where((c) => !known.contains(c.id)),
            ],
            page: next.page,
            hasMore: next.hasMore,
            total: next.total,
            loadingMore: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('Loading more coupons failed: $e');
      if (state case CouponsLoaded current when !isClosed) {
        emit(current.copyWith(loadingMore: false, loadMoreFailed: true));
      }
    }
  }

  /// Makes [quantity] random codes, or the one [code] the partner chose,
  /// each usable [maxUses] times, and puts them first. Throws (usually an
  /// ApiException) if they couldn't be made.
  Future<List<CouponModel>> create({
    required int quantity,
    required int maxUses,
    String? code,
  }) async {
    final request = '$quantity/$maxUses/${code ?? ''}';
    final key = _pending?.request == request
        ? _pending!.key
        : newIdempotencyKey();
    _pending = (key: key, request: request);

    final coupons = await _repository.createCoupons(
      discount.id,
      idempotencyKey: key,
      quantity: quantity,
      maxUses: maxUses,
      code: code,
    );
    _pending = null;
    if (isClosed) return coupons;
    if (state case CouponsLoaded loaded) {
      final added = {for (final c in coupons) c.id};
      final shown = {for (final c in loaded.coupons) c.id};
      emit(
        loaded.copyWith(
          // The API sends them oldest first; the list is newest first.
          coupons: [
            ...coupons.reversed,
            ...loaded.coupons.where((c) => !added.contains(c.id)),
          ],
          // A retry may return codes already shown.
          total: loaded.total + added.difference(shown).length,
        ),
      );
    } else {
      await load();
    }
    return coupons;
  }

  /// Turns [coupon] on or off. Throws if the API refuses.
  Future<void> setActive(CouponModel coupon, bool active) async {
    final loaded = state;
    if (loaded is! CouponsLoaded || loaded.busy.contains(coupon.id)) return;
    emit(loaded.copyWith(busy: {...loaded.busy, coupon.id}));
    try {
      final saved = await _repository.setCouponActive(
        discount.id,
        coupon,
        active: active,
      );
      if (state case CouponsLoaded current when !isClosed) {
        emit(
          current.copyWith(
            coupons: [
              for (final c in current.coupons) c.id == saved.id ? saved : c,
            ],
          ),
        );
      }
    } on ApiException catch (e) {
      // Changed elsewhere: the next try needs its latest version.
      if (e.type == ApiErrorType.conflict && !isClosed) {
        await load();
      }
      rethrow;
    } finally {
      if (state case CouponsLoaded current when !isClosed) {
        emit(current.copyWith(busy: {...current.busy}..remove(coupon.id)));
      }
    }
  }
}
