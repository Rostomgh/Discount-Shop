part of 'coupons_cubit.dart';

@freezed
sealed class CouponsState with _$CouponsState {
  const factory CouponsState.initial() = CouponsInitial;
  const factory CouponsState.loading() = CouponsLoading;

  /// [coupons] holds the pages loaded so far, newest first. [busy] holds
  /// the ids of the codes being turned on or off.
  const factory CouponsState.loaded({
    required List<CouponModel> coupons,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(0) int total,
    @Default(false) bool loadingMore,
    @Default(false) bool loadMoreFailed,
    @Default(<int>{}) Set<int> busy,
  }) = CouponsLoaded;

  /// Usually an ApiException.
  const factory CouponsState.error(Object error) = CouponsError;
}
