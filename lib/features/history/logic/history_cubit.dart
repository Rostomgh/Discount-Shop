import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/session_scope.dart';
import '../model/history_filter_model.dart';
import '../model/history_repository.dart';
import '../model/redemption_model.dart';

part 'history_state.dart';
part 'history_cubit.freezed.dart';

/// The discounts applied in the store (from the API), page after page, with
/// filters (period, status, branch) and a search in the loaded ones. App-wide, so the scanner
/// can add the ones it applies.
class HistoryCubit extends Cubit<HistoryState> with SessionScope<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryState.initial());

  final HistoryRepository _repository;

  Future<void> load() async {
    if (state is HistoryLoading) return;
    final session = this.session;
    emit(const HistoryState.loading());
    try {
      final page = await _repository.getRedemptions();
      if (!isCurrent(session)) return;
      emit(
        HistoryState.loaded(
          redemptions: page.items,
          page: page.page,
          hasMore: page.hasMore,
          total: page.total,
        ),
      );
    } catch (e) {
      debugPrint('Loading the history failed: $e');
      if (isCurrent(session)) emit(HistoryState.error(e));
    }
  }

  /// Loads the first page again, keeping the shown ones until it arrives
  /// (pull to refresh). Throws if it couldn't be loaded.
  Future<void> refresh() async {
    final loaded = state;
    if (loaded is! HistoryLoaded) return load();
    final session = this.session;
    final page = await _repository.getRedemptions(filter: loaded.filter);
    if (state case HistoryLoaded current
        when isCurrent(session) && current.filter == loaded.filter) {
      emit(
        current.copyWith(
          redemptions: page.items,
          page: page.page,
          hasMore: page.hasMore,
          total: page.total,
          loadingMore: false,
          loadMoreFailed: false,
        ),
      );
    }
  }

  /// Loads the next page, when there is one.
  Future<void> loadMore() async {
    final loaded = state;
    if (loaded is! HistoryLoaded ||
        !loaded.hasMore ||
        loaded.loadingMore ||
        loaded.filtering) {
      return;
    }
    final session = this.session;
    emit(loaded.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final next = await _repository.getRedemptions(
        page: loaded.page + 1,
        filter: loaded.filter,
      );
      if (state case HistoryLoaded current
          when isCurrent(session) && current.filter == loaded.filter) {
        final known = {for (final r in current.redemptions) r.id};
        emit(
          current.copyWith(
            redemptions: [
              ...current.redemptions,
              ...next.items.where((r) => !known.contains(r.id)),
            ],
            page: next.page,
            hasMore: next.hasMore,
            total: next.total,
            loadingMore: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('Loading more history failed: $e');
      if (state case HistoryLoaded current when isCurrent(session)) {
        emit(current.copyWith(loadingMore: false, loadMoreFailed: true));
      }
    }
  }

  /// Shows what [filter] keeps. Throws if it couldn't be loaded; the list
  /// shown before stays.
  Future<void> applyFilter(HistoryFilterModel filter) async {
    final loaded = state;
    if (loaded is! HistoryLoaded || loaded.filter == filter) return;
    final session = this.session;
    emit(loaded.copyWith(filter: filter, filtering: true));
    try {
      final page = await _repository.getRedemptions(filter: filter);
      if (state case HistoryLoaded current
          when isCurrent(session) && current.filter == filter) {
        emit(
          current.copyWith(
            redemptions: page.items,
            page: page.page,
            hasMore: page.hasMore,
            total: page.total,
            filtering: false,
            loadingMore: false,
            loadMoreFailed: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('Filtering the history failed: $e');
      if (state case HistoryLoaded current
          when isCurrent(session) && current.filter == filter) {
        emit(current.copyWith(filter: loaded.filter, filtering: false));
      }
      rethrow;
    }
  }

  /// The history the filter keeps (every page) as a CSV file. Throws an
  /// ApiException, e.g. when too many transactions match.
  Future<Uint8List> export() => _repository.export(filter);

  /// What the history shows.
  HistoryFilterModel get filter => switch (state) {
    HistoryLoaded(:final filter) => filter,
    _ => const HistoryFilterModel(),
  };

  void search(String query) {
    if (state case HistoryLoaded loaded) emit(loaded.copyWith(query: query));
  }

  /// Puts a discount just applied first, when it belongs to the list shown.
  void addRedemption(RedemptionModel redemption) {
    final loaded = state;
    if (loaded is! HistoryLoaded) return;
    if (!loaded.filter.includes(redemption)) return;
    if (loaded.redemptions.any((r) => r.id == redemption.id)) return;
    emit(
      loaded.copyWith(
        redemptions: [redemption, ...loaded.redemptions],
        total: loaded.total + 1,
      ),
    );
  }

  /// Cancels [redemption] for [reason]. Throws (usually an ApiException,
  /// e.g. once the 15 minutes have passed) if the API refuses.
  Future<RedemptionModel> cancel(
    RedemptionModel redemption,
    String reason,
  ) async {
    final loaded = state;
    final session = this.session;
    if (loaded is HistoryLoaded) {
      emit(loaded.copyWith(busy: {...loaded.busy, redemption.id}));
    }
    try {
      final cancelled = await _repository.cancel(redemption, reason);
      if (state case HistoryLoaded current when isCurrent(session)) {
        emit(
          current.copyWith(
            redemptions: [
              for (final r in current.redemptions)
                r.id == cancelled.id ? cancelled : r,
            ],
          ),
        );
      }
      return cancelled;
    } finally {
      if (state case HistoryLoaded current when isCurrent(session)) {
        emit(current.copyWith(busy: {...current.busy}..remove(redemption.id)));
      }
    }
  }

  /// Forgets the history, e.g. on log out. What was still loading is
  /// dropped when it arrives.
  void reset() {
    newSession();
    emit(const HistoryState.initial());
  }
}
