import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The statistics call of the API, with the saved token. Every status comes
/// back as a response; StatisticsRepository turns errors into
/// ApiExceptions.
class StatisticsApi {
  /// The completed redemptions of the store (the partner's branches for
  /// staff) from [query]'s from to its to (YYYY-MM-DD, both included, at
  /// most 366 days; the last 30 days without them), in one branch_id or
  /// all. group_by (branch or offer) adds a comparison, 20 rows a page.
  /// 200: {"data": {"currency": "DZD", "period": {"from": "2026-11-11",
  /// "to": "2026-12-10", "timezone": "Africa/Algiers"}, "summary":
  /// {"transactions": 42, "unique_members": 30, "repeat_members": 8,
  /// "repeat_rate_percent": 26.67, "total_discount_minor": 1250000,
  /// "unpriced_transactions": 2}, "hourly": [{"hour": 0, "transactions":
  /// 0}, ... 24 hours], "peak_hours": [18], "breakdown": null or
  /// {"group_by": "offer", "data": [{"id": 3, "name": "...", ...the summary's
  /// figures}], "pagination": {...}}}}; 403 without the view_history
  /// permission or when the store is suspended; 429 after 20 a minute.
  Future<Response<dynamic>> statistics(int shop, Map<String, dynamic> query) =>
      DioHelper.getData(
        url: Endpoints.shopRedemptionStatistics(shop),
        query: query,
      );
}
