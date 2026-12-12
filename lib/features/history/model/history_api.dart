import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The redemption history calls of the API, with the saved token. Every
/// status comes back as a response; HistoryRepository turns errors into
/// ApiExceptions.
class HistoryApi {
  /// The discounts applied in the store's branches (the partner's branches
  /// for staff), newest first, 20 per page. [filter]: date (YYYY-MM-DD, one
  /// day) or from and to (both included), status (completed or cancelled),
  /// branch_id, offer_id. 200: {"data": [{"id": "uuid", "branch_id": 1,
  /// "offer_id": 3, "purchase_minor": 250000, "discount_minor": 25000,
  /// "status": "completed", "offer_snapshot": {"title": "...", ...},
  /// "lines": [...], "created_at": "..."}], "pagination": {...}}; 403
  /// without the view_history permission.
  Future<Response<dynamic>> redemptions(
    int shop, {
    required int page,
    Map<String, dynamic> filter = const {},
  }) => DioHelper.getData(
    url: Endpoints.shopRedemptions(shop),
    query: {'page': page, ...filter},
  );

  /// The history matching [filter] (as [redemptions]) as a UTF-8 CSV file:
  /// id, shop_id, branch_id, offer_id, status, purchase_minor,
  /// discount_minor, coins_spent, coins_returned, coin_return_status,
  /// created_at, cancelled_at. 422 when more than 10 000 match (narrow the
  /// filters); 429 after 6 a minute.
  Future<Response<dynamic>> export(int shop, Map<String, dynamic> filter) =>
      DioHelper.download(
        url: Endpoints.shopRedemptionsExport(shop),
        query: filter,
      );

  /// Cancels a redemption, within 15 minutes; the member gets their coins
  /// back. 200: {"data": {the redemption}}; 422 once it's too late.
  Future<Response<dynamic>> cancel(String redemption, String reason) =>
      DioHelper.postData(
        url: Endpoints.cancelRedemption(redemption),
        data: {'reason': reason},
      );
}
