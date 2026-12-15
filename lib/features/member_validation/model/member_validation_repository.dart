import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../discounts/model/discount_model.dart';
import '../../discounts/model/discounts_repository.dart';
import '../../history/model/redemption_model.dart';
import '../../products/model/product_model.dart';
import '../../products/model/products_repository.dart';
import '../../profile/model/profile_repository.dart';
import 'member_model.dart';
import 'member_validation_api.dart';
import 'redemption_input_model.dart';

/// Checks member cards and applies discounts, in the branch the partner
/// works in (from [ProfileRepository]). Every method throws an
/// ApiException when the API refuses or can't be reached (of type noBranch
/// when the store has no active branch).
class MemberValidationRepository {
  MemberValidationRepository(
    this._api,
    this._store,
    this._discounts,
    this._products,
  );

  final MemberValidationApi _api;
  final ProfileRepository _store;
  final DiscountsRepository _discounts;
  final ProductsRepository _products;

  /// The member of the card [cardCode] (20 digits), if their membership is
  /// paid.
  Future<MemberModel> verify(String cardCode) async {
    final branchId = await _store.branchId();
    final body = await sendRequest(
      () => _api.verifyCard(branchId: branchId, cardCode: cardCode),
    );
    return MemberModel.fromJson(dataObject(body));
  }

  /// The store's discounts members can use now in this branch.
  Future<List<DiscountModel>> usableDiscounts() async {
    final branchId = await _store.branchId();
    final discounts = await _discounts.getDiscounts();
    return discounts.where((d) => d.usableAt(branchId)).toList();
  }

  Future<ProductModel> product(int id) => _products.getProduct(id);

  /// Applies [offerId] to the member's purchase. A retry with the same
  /// [idempotencyKey] returns the first result instead of applying it
  /// twice. With [expectedCoinCost] (the coin cost the partner saw), the
  /// API refuses with a 409 when an administrator has changed it since.
  Future<RedemptionModel> redeem({
    required String idempotencyKey,
    required String cardCode,
    required int offerId,
    required RedemptionInputModel input,
    int? expectedCoinCost,
  }) async {
    final branchId = await _store.branchId();
    final body = await sendRequest(
      () => _api.redeem({
        'idempotency_key': idempotencyKey,
        'branch_id': branchId,
        'card_code': cardCode,
        'offer_id': offerId,
        'expected_coin_cost': ?expectedCoinCost,
        ...input.toJson(),
      }),
    );
    return RedemptionModel.fromJson(dataObject(body));
  }
}
