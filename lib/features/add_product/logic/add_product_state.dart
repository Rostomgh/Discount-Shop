part of 'add_product_cubit.dart';

@freezed
sealed class AddProductState with _$AddProductState {
  const factory AddProductState({
    /// The new photo, taken or picked; null while there is none.
    String? imagePath,

    /// The edited product's photo, shown until a new one replaces it.
    String? photoUrl,

    /// The live camera shows although the product has a photo.
    @Default(false) bool retaking,
    @Default(false) bool flashOn,

    /// A product category (GET categories); null when none is chosen.
    int? categoryId,

    /// The category's name, once known.
    String? categoryName,

    /// The product's tags, in order.
    @Default(<String>[]) List<String> tags,

    /// The product (then its photo) is being sent.
    @Default(false) bool saving,
  }) = _AddProductState;

  const AddProductState._();

  /// No photo to show: the live camera shows.
  bool get showsCamera => imagePath == null && (photoUrl == null || retaking);
}
