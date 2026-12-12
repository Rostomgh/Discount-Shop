import 'dart:typed_data';

import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../profile/model/profile_repository.dart';
import 'history_api.dart';
import 'history_filter_model.dart';
import 'redemption_model.dart';

/// The discounts applied in the store, from the API. The store comes from
/// [ProfileRepository]. Every method throws an ApiException when the API
/// refuses or can't be reached.
class HistoryRepository {
  HistoryRepository(this._api, this._store);

  final HistoryApi _api;
  final ProfileRepository _store;

  /// One page (20) of the history matching [filter], newest first.
  Future<Paginated<RedemptionModel>> getRedemptions({
    int page = 1,
    HistoryFilterModel filter = const HistoryFilterModel(),
  }) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.redemptions(shop, page: page, filter: filter.toQuery()),
    );
    return Paginated.fromJson(body, RedemptionModel.fromJson);
  }

  /// The history matching [filter] as a CSV file.
  Future<Uint8List> export(HistoryFilterModel filter) async {
    final shop = await _store.shopId();
    return sendDownload(() => _api.export(shop, filter.toQuery()));
  }

  /// Cancels [redemption] for [reason] and returns it as it is now.
  Future<RedemptionModel> cancel(
    RedemptionModel redemption,
    String reason,
  ) async {
    final body = await sendRequest(() => _api.cancel(redemption.id, reason));
    return RedemptionModel.fromJson(dataObject(body));
  }
}
