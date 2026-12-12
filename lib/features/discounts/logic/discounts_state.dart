part of 'discounts_cubit.dart';

@freezed
sealed class DiscountsState with _$DiscountsState {
  const factory DiscountsState.initial() = DiscountsInitial;
  const factory DiscountsState.loading() = DiscountsLoading;

  /// [busy] holds the ids of the discounts being paused or reactivated.
  const factory DiscountsState.loaded({
    required List<DiscountModel> discounts,
    @Default(<int>{}) Set<int> busy,
  }) = DiscountsLoaded;

  /// Usually an ApiException.
  const factory DiscountsState.error(Object error) = DiscountsError;
}
