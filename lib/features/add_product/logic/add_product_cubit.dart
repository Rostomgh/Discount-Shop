import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/constant/constant.dart';
import '../../../shared/utils/errors.dart';
import '../../products/model/product_model.dart';
import '../../products/model/products_repository.dart';

part 'add_product_state.dart';
part 'add_product_cubit.freezed.dart';

/// The photo, category and tags of the product being added or edited, and
/// its saving. The text fields live in the screen's form. Created for each
/// visit of the screen.
class AddProductCubit extends Cubit<AddProductState> {
  /// [product] is the product to edit (null for a new one); [imagePath] is
  /// set when the photo was picked from the gallery before.
  AddProductCubit(this._repository, {ProductModel? product, String? imagePath})
    : _product = product,
      super(
        AddProductState(
          imagePath: imagePath,
          photoUrl: product?.image?.url,
          categoryId: product?.categoryId,
          tags: product?.tags ?? const [],
        ),
      ) {
    if (product?.categoryId case final id?) _nameCategory(id);
  }

  final ProductsRepository _repository;
  ProductModel? _product;

  /// The product being edited, as last loaded; null for a new product.
  ProductModel? get product => _product;

  /// Translation keys of the suggested tags; the tag saved is the text.
  static const quickTags = ['tag_new', 'tag_best_seller', 'tag_limited'];

  void setImage(String path) =>
      emit(state.copyWith(imagePath: path, retaking: false));

  /// Back to the live camera.
  void clearImage() => emit(state.copyWith(imagePath: null, retaking: true));

  void toggleFlash() => emit(state.copyWith(flashOn: !state.flashOn));

  void selectCategory(ProductCategoryModel category) => emit(
    state.copyWith(categoryId: category.id, categoryName: category.name),
  );

  bool hasTag(String tag) =>
      state.tags.any((t) => t.toLowerCase() == tag.trim().toLowerCase());

  /// Adds [tag], or removes it when it's there (ignoring case). A tag
  /// beyond the maximum is ignored.
  void toggleTag(String tag) {
    final text = tag.trim();
    if (text.isEmpty) return;
    final tags = [...state.tags];
    final index = tags.indexWhere((t) => t.toLowerCase() == text.toLowerCase());
    if (index >= 0) {
      tags.removeAt(index);
    } else if (tags.length < AppConstants.productMaxTags) {
      tags.add(text);
    } else {
      return;
    }
    emit(state.copyWith(tags: tags));
  }

  /// Every product category. Throws if they couldn't be loaded.
  Future<List<ProductCategoryModel>> categories() =>
      _repository.getCategories();

  /// Names the edited product's category in the form.
  Future<void> _nameCategory(int id) async {
    try {
      final categories = await _repository.getCategories();
      final category = categories.where((c) => c.id == id).firstOrNull;
      if (!isClosed && category != null && state.categoryId == id) {
        emit(state.copyWith(categoryName: category.name));
      }
    } catch (e) {
      debugPrint('Loading product categories failed: $e');
    }
  }

  /// Creates the product (or saves the edited one), then sends the new
  /// photo, which replaces the old ones. Throws (usually an ApiException)
  /// if the product couldn't be saved; [photoError] tells when it was saved
  /// but its photo couldn't be sent.
  Future<({ProductModel product, Object? photoError})> save(
    ProductInputModel input,
  ) async {
    if (state.saving) throw StateError('Already saving');
    emit(state.copyWith(saving: true));
    try {
      final edited = _product;
      ProductModel saved;
      try {
        saved = edited == null
            ? await _repository.create(input)
            : await _repository.update(edited, input);
      } on ApiException catch (e) {
        // Changed elsewhere: the next try is sent with its latest version.
        if (edited != null && e.type == ApiErrorType.conflict) {
          await _reload(edited.id);
        }
        rethrow;
      }
      // Saved: a retry after a photo failure edits it instead of adding
      // it again.
      _product = saved;

      Object? photoError;
      final path = state.imagePath;
      if (path != null) {
        try {
          await _repository.uploadImage(saved.id, path);
          // The new photo is the product's photo: the old ones go.
          for (final image in saved.images) {
            await _repository.deleteImage(saved.id, image.id);
          }
        } catch (e) {
          debugPrint('Sending the photo failed: $e');
          photoError = e;
        }
        // Its pictures (and so its version) changed.
        saved = await _reload(saved.id) ?? saved;
      }
      return (product: saved, photoError: photoError);
    } finally {
      if (!isClosed) emit(state.copyWith(saving: false));
    }
  }

  Future<ProductModel?> _reload(int id) async {
    try {
      return _product = await _repository.getProduct(id);
    } catch (e) {
      debugPrint('Reloading the product failed: $e');
      return null;
    }
  }
}
