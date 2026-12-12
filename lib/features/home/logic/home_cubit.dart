import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/session_scope.dart';
import '../../products/model/product_model.dart';
import '../../products/model/products_repository.dart';

part 'home_state.dart';
part 'home_cubit.freezed.dart';

/// The store's products (from the API), page after page, with a category
/// filter. App-wide, so the product pages can update the list.
class HomeCubit extends Cubit<HomeState> with SessionScope<HomeState> {
  HomeCubit(this._repository) : super(const HomeState.initial());

  final ProductsRepository _repository;

  /// Every product category, to name the chips; loaded once.
  List<ProductCategoryModel> _allCategories = const [];

  Future<void> load() async {
    if (state is HomeLoading) return;
    final session = this.session;
    emit(const HomeState.loading());
    try {
      // At the same time; the categories never throw.
      final categories = _allCategories.isEmpty
          ? _loadCategories()
          : Future<void>.value();
      final page = await _repository.getProducts();
      await categories;
      if (!isCurrent(session)) return;
      emit(
        HomeState.loaded(
          products: page.items,
          categories: _chips(page.items),
          page: page.page,
          hasMore: page.hasMore,
          total: page.total,
        ),
      );
    } catch (e) {
      debugPrint('Loading products failed: $e');
      if (isCurrent(session)) emit(HomeState.error(e));
    }
  }

  /// Categories only name the chips: without them, there are no chips.
  Future<void> _loadCategories() async {
    try {
      _allCategories = await _repository.getCategories();
    } catch (e) {
      debugPrint('Loading product categories failed: $e');
    }
  }

  /// The categories of [products], by name, plus the selected one.
  List<ProductCategoryModel> _chips(
    List<ProductModel> products, {
    List<ProductCategoryModel> current = const [],
    int? selected,
  }) {
    final ids = {
      for (final product in products) ?product.categoryId,
      for (final category in current) category.id,
      ?selected,
    };
    return _allCategories.where((c) => ids.contains(c.id)).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  /// Loads the first page again, keeping the shown products until it
  /// arrives (pull to refresh). Throws if it couldn't be loaded.
  Future<void> refresh() async {
    final loaded = state;
    if (loaded is! HomeLoaded) return load();
    final session = this.session;
    if (_allCategories.isEmpty) await _loadCategories();
    final page = await _repository.getProducts(categoryId: loaded.categoryId);
    if (state case HomeLoaded current when isCurrent(session)) {
      emit(
        current.copyWith(
          products: page.items,
          categories: _chips(
            page.items,
            current: loaded.categoryId == null ? const [] : current.categories,
            selected: current.categoryId,
          ),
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
    if (loaded is! HomeLoaded ||
        !loaded.hasMore ||
        loaded.loadingMore ||
        loaded.filtering) {
      return;
    }
    final session = this.session;
    emit(loaded.copyWith(loadingMore: true, loadMoreFailed: false));
    try {
      final next = await _repository.getProducts(
        page: loaded.page + 1,
        categoryId: loaded.categoryId,
      );
      if (state case HomeLoaded current
          when isCurrent(session) && current.categoryId == loaded.categoryId) {
        final known = {for (final p in current.products) p.id};
        final products = [
          ...current.products,
          ...next.items.where((p) => !known.contains(p.id)),
        ];
        emit(
          current.copyWith(
            products: products,
            categories: _chips(
              products,
              current: current.categories,
              selected: current.categoryId,
            ),
            page: next.page,
            hasMore: next.hasMore,
            total: next.total,
            loadingMore: false,
          ),
        );
      }
    } catch (e) {
      debugPrint('Loading more products failed: $e');
      if (state case HomeLoaded current when isCurrent(session)) {
        emit(current.copyWith(loadingMore: false, loadMoreFailed: true));
      }
    }
  }

  /// Shows the products of [categoryId] only (null: every product).
  Future<void> selectCategory(int? categoryId) async {
    final loaded = state;
    if (loaded is! HomeLoaded || loaded.categoryId == categoryId) return;
    final session = this.session;
    emit(loaded.copyWith(categoryId: categoryId, filtering: true));
    try {
      final page = await _repository.getProducts(categoryId: categoryId);
      if (state case HomeLoaded current
          when isCurrent(session) && current.categoryId == categoryId) {
        emit(
          current.copyWith(
            products: page.items,
            categories: _chips(
              page.items,
              current: current.categories,
              selected: categoryId,
            ),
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
      debugPrint('Filtering products failed: $e');
      // Back to the list that was shown.
      if (state case HomeLoaded current when isCurrent(session)) {
        emit(current.copyWith(categoryId: loaded.categoryId, filtering: false));
      }
      rethrow;
    }
  }

  /// Puts a new [product] first.
  void addProduct(ProductModel product) {
    if (state case HomeLoaded loaded) {
      final shown =
          loaded.categoryId == null || loaded.categoryId == product.categoryId;
      emit(
        loaded.copyWith(
          products: shown ? [product, ...loaded.products] : loaded.products,
          categories: _chips(
            [product],
            current: loaded.categories,
            selected: loaded.categoryId,
          ),
          total: shown ? loaded.total + 1 : loaded.total,
        ),
      );
    } else {
      load();
    }
  }

  /// Shows [product]'s new details.
  void replaceProduct(ProductModel product) {
    if (state case HomeLoaded loaded) {
      emit(
        loaded.copyWith(
          products: [
            for (final p in loaded.products) p.id == product.id ? product : p,
          ],
          categories: _chips(
            [product],
            current: loaded.categories,
            selected: loaded.categoryId,
          ),
        ),
      );
    }
  }

  /// Archives [product] and takes it off the list. Throws (usually an
  /// ApiException) if the API refuses.
  Future<void> archive(ProductModel product) async {
    final session = this.session;
    await _repository.archive(product);
    if (state case HomeLoaded loaded when isCurrent(session)) {
      final kept = loaded.products.where((p) => p.id != product.id).toList();
      emit(
        loaded.copyWith(
          products: kept,
          total: kept.length < loaded.products.length
              ? loaded.total - 1
              : loaded.total,
        ),
      );
    }
  }

  /// The product categories, e.g. for the product form. Throws if they
  /// couldn't be loaded.
  Future<List<ProductCategoryModel>> categories() =>
      _repository.getCategories();

  /// Forgets the products, e.g. on log out. What was still loading is
  /// dropped when it arrives.
  void reset() {
    newSession();
    _allCategories = const [];
    emit(const HomeState.initial());
  }
}
