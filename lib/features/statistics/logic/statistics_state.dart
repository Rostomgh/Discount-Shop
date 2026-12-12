part of 'statistics_cubit.dart';

/// Every state has the [filter] the partner chose.
@freezed
sealed class StatisticsState with _$StatisticsState {
  const factory StatisticsState.loading({
    required StatisticsFilterModel filter,
  }) = StatisticsLoading;

  /// [statistics] of [filter]; [rows] holds the comparison's pages loaded
  /// so far. While [reloading], they are still the previous filter's.
  const factory StatisticsState.loaded({
    required StatisticsFilterModel filter,
    required StatisticsModel statistics,
    @Default([]) List<StatisticsRowModel> rows,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(false) bool loadingMore,
    @Default(false) bool loadMoreFailed,
    @Default(false) bool reloading,
  }) = StatisticsLoaded;

  /// Usually an ApiException.
  const factory StatisticsState.error({
    required StatisticsFilterModel filter,
    required Object error,
  }) = StatisticsError;
}
