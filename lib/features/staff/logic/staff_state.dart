part of 'staff_cubit.dart';

@freezed
sealed class StaffState with _$StaffState {
  const factory StaffState.initial() = StaffInitial;
  const factory StaffState.loading() = StaffLoading;

  /// [total] counts the members of every page.
  const factory StaffState.loaded({
    required List<StaffModel> members,
    required int page,
    required bool hasMore,
    required int total,
    @Default(false) bool loadingMore,
    @Default(false) bool loadMoreFailed,
  }) = StaffLoaded;

  /// Usually an ApiException.
  const factory StaffState.error(Object error) = StaffError;
}
