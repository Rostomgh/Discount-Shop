import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../profile/model/profile_repository.dart';
import 'statistics_api.dart';
import 'statistics_filter_model.dart';
import 'statistics_model.dart';

/// The store's statistics, from the API. The store comes from
/// [ProfileRepository]. Throws an ApiException when the API refuses or
/// can't be reached.
class StatisticsRepository {
  StatisticsRepository(this._api, this._store);

  final StatisticsApi _api;
  final ProfileRepository _store;

  /// The statistics of [filter], with the comparison's [page].
  Future<StatisticsModel> getStatistics(
    StatisticsFilterModel filter, {
    int page = 1,
  }) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.statistics(shop, filter.toQuery(page: page)),
    );
    return StatisticsModel.fromJson(dataObject(body));
  }
}
