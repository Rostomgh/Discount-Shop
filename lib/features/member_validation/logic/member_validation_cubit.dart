import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/functions.dart';
import '../../discounts/model/discount_model.dart';
import '../../history/model/redemption_model.dart';
import '../../products/model/product_model.dart';
import '../model/member_model.dart';
import '../model/member_validation_repository.dart';
import '../model/redemption_input_model.dart';

part 'member_validation_state.dart';
part 'member_validation_cubit.freezed.dart';

/// The member whose card was scanned, the discounts they can use here, and
/// applying one. Created for each scanned card.
class MemberValidationCubit extends Cubit<MemberValidationState> {
  MemberValidationCubit(this._repository, {required this.code})
    : super(const MemberValidationState.loading());

  final MemberValidationRepository _repository;

  /// The 20 digits of the member's QR code.
  final String code;

  /// The last purchase sent and its idempotency key: sending the same
  /// purchase again (e.g. after a timeout) reuses the key, so the discount
  /// can't be applied twice.
  String? _sentFingerprint;
  String? _sentKey;

  Future<void> load() async {
    emit(const MemberValidationState.loading());
    try {
      final member = await _repository.verify(code);
      final offers = await _repository.usableDiscounts();
      if (isClosed) return;
      // A single discount is picked already.
      final only = offers.length == 1 ? offers.first : null;
      emit(
        MemberValidationState.loaded(
          member: member,
          offers: offers,
          selectedId: only?.id,
        ),
      );
      if (only != null) await _loadProducts(only);
    } catch (e) {
      debugPrint('Checking the card failed: $e');
      if (!isClosed) emit(MemberValidationState.error(e));
    }
  }

  void selectOffer(DiscountModel offer) {
    if (state case MemberValidationLoaded loaded when !loaded.redeeming) {
      emit(loaded.copyWith(selectedId: offer.id));
      _loadProducts(offer);
    }
  }

  /// The products [offer] is about, for their prices. Without them, the
  /// discount can still be applied (the API knows the prices).
  Future<void> _loadProducts(DiscountModel offer) async {
    final ids = {
      ?offer.productId,
      for (final item in offer.bundleItems) item.productId,
    };
    for (final id in ids) {
      if (state case MemberValidationLoaded(
        :final products,
      ) when products.containsKey(id)) {
        continue;
      }
      try {
        final product = await _repository.product(id);
        if (state case MemberValidationLoaded current when !isClosed) {
          emit(current.copyWith(products: {...current.products, id: product}));
        }
      } catch (e) {
        debugPrint('Loading product $id failed: $e');
      }
    }
  }

  /// Applies [offer] to the purchase [input]. Throws (usually an
  /// ApiException with the reason) if the API refuses.
  Future<RedemptionModel> redeem(
    DiscountModel offer,
    RedemptionInputModel input,
  ) async {
    final loaded = state;
    if (loaded is! MemberValidationLoaded || loaded.redeeming) {
      throw StateError('Nothing to apply now');
    }
    final fingerprint = '${offer.id}:${input.fingerprint}';
    if (fingerprint != _sentFingerprint) {
      _sentFingerprint = fingerprint;
      _sentKey = newIdempotencyKey();
    }
    emit(loaded.copyWith(redeeming: true));
    try {
      return await _repository.redeem(
        idempotencyKey: _sentKey!,
        cardCode: code,
        offerId: offer.id,
        input: input,
      );
    } finally {
      if (state case MemberValidationLoaded current when !isClosed) {
        emit(current.copyWith(redeeming: false));
      }
    }
  }
}
