import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../model/support_repository.dart';
import '../model/support_request_model.dart';

part 'support_state.dart';
part 'support_cubit.freezed.dart';

/// The account's messages to the support team, page after page. Created for
/// each visit of the support page.
class SupportCubit extends Cubit<SupportState> {
  SupportCubit(this._repository) : super(const SupportState.initial());

  final SupportRepository _repository;

  Future<void> load() async {
    if (state is SupportLoading) return;
    emit(const SupportState.loading());
    try {
      final page = await _repository.getRequests();
      if (isClosed) return;
      emit(
        SupportState.loaded(
          requests: page.items,
          page: page.page,
          hasMore: page.hasMore,
          total: page.total,
        ),
      );
    } catch (e) {
      debugPrint('Loading the support messages failed: $e');
      if (!isClosed) emit(SupportState.error(e));
    }
  }

  /// Loads the first page again, keeping the shown messages until it
  /// arrives (pull to refresh). Throws if it couldn't be loaded.
  Future<void> refresh() async {
    if (state is! SupportLoaded) return load();
    final page = await _repository.getRequests();
    if (state case SupportLoaded current when !isClosed) {
      emit(
        current.copyWith(
          requests: page.items,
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
    if (loaded is! SupportLoaded || !loaded.hasMore || loaded.loadingMore) {
      return;
    }
    emit(loaded.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final next = await _repository.getRequests(page: loaded.page + 1);
      if (state case SupportLoaded current when !isClosed) {
        final known = {for (final r in current.requests) r.id};
        emit(
          current.copyWith(
            requests: [
              ...current.requests,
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
      debugPrint('Loading more support messages failed: $e');
      if (state case SupportLoaded current when !isClosed) {
        emit(current.copyWith(loadingMore: false, loadMoreFailed: true));
      }
    }
  }

  /// Puts [request], just sent, first.
  void sent(SupportRequestModel request) {
    final loaded = state;
    if (loaded is! SupportLoaded) {
      load();
      return;
    }
    if (loaded.requests.any((r) => r.id == request.id)) return;
    emit(
      loaded.copyWith(
        requests: [request, ...loaded.requests],
        total: loaded.total + 1,
      ),
    );
  }
}
