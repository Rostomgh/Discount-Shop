part of 'member_validation_cubit.dart';

@freezed
sealed class MemberValidationState with _$MemberValidationState {
  /// The card is being checked.
  const factory MemberValidationState.loading() = MemberValidationLoading;

  /// [offers] are the discounts the member can use here now; [selectedId]
  /// is null until the partner picks one. [products] has the products of
  /// the picked discounts, once loaded (for their prices).
  const factory MemberValidationState.loaded({
    required MemberModel member,
    required List<DiscountModel> offers,
    int? selectedId,
    @Default(<int, ProductModel>{}) Map<int, ProductModel> products,

    /// The discount is being applied.
    @Default(false) bool redeeming,
  }) = MemberValidationLoaded;

  /// Usually an ApiException: the card is unknown, its code is too old,
  /// the membership has ended, or the API can't be reached.
  const factory MemberValidationState.error(Object error) =
      MemberValidationError;
}
