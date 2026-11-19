part of 'history_cubit.dart';

@freezed
sealed class HistoryState with _$HistoryState {
  const factory HistoryState.initial() = HistoryInitial;
  const factory HistoryState.loading() = HistoryLoading;

  /// [redemptions] holds the pages loaded so far, newest first, of the day
  /// [date] (null: every day). [total] counts them on every page. [query]
  /// filters the loaded ones. [busy] has the ones being cancelled.
  const factory HistoryState.loaded({
    required List<RedemptionModel> redemptions,
    DateTime? date,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(0) int total,
    @Default(false) bool loadingMore,
    @Default(false) bool loadMoreFailed,

    /// Another day's history is loading.
    @Default(false) bool filtering,
    @Default('') String query,
    @Default(<String>{}) Set<String> busy,
  }) = HistoryLoaded;

  /// Usually an ApiException.
  const factory HistoryState.error(Object error) = HistoryError;
}
