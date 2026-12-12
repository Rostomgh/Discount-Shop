part of 'history_cubit.dart';

@freezed
sealed class HistoryState with _$HistoryState {
  const factory HistoryState.initial() = HistoryInitial;
  const factory HistoryState.loading() = HistoryLoading;

  /// [redemptions] holds the pages loaded so far, newest first, of what
  /// [filter] keeps. [total] counts them on every page. [query] searches the
  /// loaded ones. [busy] has the ones being cancelled.
  const factory HistoryState.loaded({
    required List<RedemptionModel> redemptions,
    @Default(HistoryFilterModel()) HistoryFilterModel filter,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(0) int total,
    @Default(false) bool loadingMore,
    @Default(false) bool loadMoreFailed,

    /// The history of another filter is loading.
    @Default(false) bool filtering,
    @Default('') String query,
    @Default(<String>{}) Set<String> busy,
  }) = HistoryLoaded;

  /// Usually an ApiException.
  const factory HistoryState.error(Object error) = HistoryError;
}
