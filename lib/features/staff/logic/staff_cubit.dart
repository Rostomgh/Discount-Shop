import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../model/staff_model.dart';
import '../model/staff_repository.dart';

part 'staff_state.dart';
part 'staff_cubit.freezed.dart';

/// The store's staff, page after page. Created for each visit of the staff
/// page.
class StaffCubit extends Cubit<StaffState> {
  StaffCubit(this._repository) : super(const StaffState.initial());

  final StaffRepository _repository;

  Future<void> load() async {
    if (state is StaffLoading) return;
    emit(const StaffState.loading());
    try {
      final page = await _repository.getStaff();
      if (isClosed) return;
      emit(
        StaffState.loaded(
          members: page.items,
          page: page.page,
          hasMore: page.hasMore,
          total: page.total,
        ),
      );
    } catch (e) {
      debugPrint('Loading the staff failed: $e');
      if (!isClosed) emit(StaffState.error(e));
    }
  }

  /// Loads the first page again, keeping the shown staff until it arrives
  /// (pull to refresh). Throws if it couldn't be loaded.
  Future<void> refresh() async {
    if (state is! StaffLoaded) return load();
    final page = await _repository.getStaff();
    if (state case StaffLoaded current when !isClosed) {
      emit(
        current.copyWith(
          members: page.items,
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
    if (loaded is! StaffLoaded || !loaded.hasMore || loaded.loadingMore) {
      return;
    }
    emit(loaded.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final next = await _repository.getStaff(page: loaded.page + 1);
      if (state case StaffLoaded current when !isClosed) {
        final known = {for (final m in current.members) m.userId};
        emit(
          current.copyWith(
            members: [
              ...current.members,
              ...next.items.where((m) => !known.contains(m.userId)),
            ],
            page: next.page,
            hasMore: next.hasMore,
            total: next.total,
            loadingMore: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('Loading more staff failed: $e');
      if (state case StaffLoaded current when !isClosed) {
        emit(current.copyWith(loadingMore: false, loadMoreFailed: true));
      }
    }
  }

  /// Shows [member], just added (first) or changed (in its place).
  void saved(StaffModel member) {
    final loaded = state;
    if (loaded is! StaffLoaded) {
      load();
      return;
    }
    final known = loaded.members.any((m) => m.userId == member.userId);
    emit(
      loaded.copyWith(
        members: known
            ? [
                for (final m in loaded.members)
                  m.userId == member.userId ? member : m,
              ]
            : [member, ...loaded.members],
        total: known ? loaded.total : loaded.total + 1,
      ),
    );
  }
}
