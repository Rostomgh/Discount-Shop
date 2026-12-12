import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/constant/enums.dart';
import '../model/statistics_filter_model.dart';
import '../model/statistics_model.dart';
import '../model/statistics_repository.dart';

part 'statistics_state.dart';
part 'statistics_cubit.freezed.dart';

/// The store's statistics for the period, branch and comparison chosen,
/// the last 30 days of every branch to start with. Created for each visit
/// of the statistics page.
class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit(
    this._repository, {
    StatisticsGroup group = StatisticsGroup.offer,
    DateTime? today,
  }) : super(
         StatisticsState.loading(
           filter: StatisticsFilterModel.of(
             StatisticsPeriod.month,
             today ?? DateTime.now(),
             group: group,
           ),
         ),
       );

  final StatisticsRepository _repository;

  /// Counts the requests: an answer is dropped once a newer one was sent.
  int _request = 0;

  /// Loads the statistics of the chosen filter (again, e.g. on Retry).
  Future<void> load() async {
    final filter = state.filter;
    final request = ++_request;
    emit(StatisticsState.loading(filter: filter));
    try {
      final statistics = await _repository.getStatistics(filter);
      if (!isClosed && request == _request) emit(_loaded(filter, statistics));
    } catch (e) {
      debugPrint('Loading the statistics failed: $e');
      if (!isClosed && request == _request) {
        emit(StatisticsState.error(filter: filter, error: e));
      }
    }
  }

  /// [period], counted back from today. Throws if it couldn't be loaded;
  /// the figures shown before stay.
  Future<void> selectPeriod(StatisticsPeriod period) =>
      _apply(state.filter.withPeriod(period, DateTime.now()));

  /// The days [from] to [to] (at most [StatisticsFilterModel.maxDays]).
  Future<void> selectDays(DateTime from, DateTime to) =>
      _apply(state.filter.withDays(from, to));

  /// One branch, or every branch when null.
  Future<void> selectBranch(int? branchId) =>
      _apply(state.filter.withBranch(branchId));

  /// Compares the branches or the discounts.
  Future<void> selectGroup(StatisticsGroup group) =>
      _apply(state.filter.withGroup(group));

  Future<void> _apply(StatisticsFilterModel filter) async {
    final shown = state;
    if (filter == shown.filter && shown is! StatisticsError) return;
    if (shown is! StatisticsLoaded) {
      emit(StatisticsState.loading(filter: filter));
      return load();
    }
    final request = ++_request;
    emit(shown.copyWith(filter: filter, reloading: true));
    try {
      final statistics = await _repository.getStatistics(filter);
      if (!isClosed && request == _request) emit(_loaded(filter, statistics));
    } catch (e) {
      debugPrint('Loading the statistics failed: $e');
      if (isClosed || request != _request) return;
      emit(shown.copyWith(reloading: false, loadingMore: false));
      rethrow;
    }
  }

  /// Loads the figures again, keeping the shown ones until they arrive
  /// (pull to refresh). Throws if they couldn't be loaded.
  Future<void> refresh() async {
    final shown = state;
    if (shown is! StatisticsLoaded) return load();
    final request = ++_request;
    try {
      final statistics = await _repository.getStatistics(shown.filter);
      if (!isClosed && request == _request) {
        emit(_loaded(shown.filter, statistics));
      }
    } catch (e) {
      if (state case StatisticsLoaded current
          when !isClosed && request == _request) {
        emit(current.copyWith(loadingMore: false));
      }
      rethrow;
    }
  }

  /// Loads the comparison's next page, when there is one.
  Future<void> loadMore() async {
    final shown = state;
    if (shown is! StatisticsLoaded ||
        !shown.hasMore ||
        shown.loadingMore ||
        shown.reloading) {
      return;
    }
    final request = _request;
    emit(shown.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final next = await _repository.getStatistics(
        shown.filter,
        page: shown.page + 1,
      );
      if (state case StatisticsLoaded current
          when !isClosed && request == _request) {
        final known = {for (final row in current.rows) row.id};
        final breakdown = next.breakdown;
        emit(
          current.copyWith(
            rows: [
              ...current.rows,
              ...?breakdown?.items.where((row) => !known.contains(row.id)),
            ],
            page: breakdown?.page ?? current.page,
            hasMore: breakdown?.hasMore ?? false,
            loadingMore: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('Loading more statistics failed: $e');
      if (state case StatisticsLoaded current
          when !isClosed && request == _request) {
        emit(current.copyWith(loadingMore: false, loadMoreFailed: true));
      }
    }
  }

  StatisticsLoaded _loaded(
    StatisticsFilterModel filter,
    StatisticsModel statistics,
  ) {
    final breakdown = statistics.breakdown;
    return StatisticsLoaded(
      filter: filter,
      statistics: statistics,
      rows: breakdown?.items ?? const [],
      page: breakdown?.page ?? 1,
      hasMore: breakdown?.hasMore ?? false,
    );
  }
}
