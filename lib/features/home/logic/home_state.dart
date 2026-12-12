part of 'home_cubit.dart';

@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.initial() = HomeInitial;
  const factory HomeState.loading() = HomeLoading;

  /// [products] holds the pages loaded so far, newest first, of the
  /// category [categoryId] (null: every category). [total] counts the
  /// products on every page. [categories] are the ones the chips offer.
  const factory HomeState.loaded({
    required List<ProductModel> products,
    @Default(<ProductCategoryModel>[]) List<ProductCategoryModel> categories,
    int? categoryId,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(0) int total,
    @Default(false) bool loadingMore,
    @Default(false) bool loadMoreFailed,

    /// Another category's products are loading.
    @Default(false) bool filtering,
  }) = HomeLoaded;

  /// Usually an ApiException.
  const factory HomeState.error(Object error) = HomeError;
}
