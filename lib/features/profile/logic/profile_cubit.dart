import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../shared/utils/session_scope.dart';
import '../model/branch_model.dart';
import '../model/business_category_model.dart';
import '../model/profile_repository.dart';
import '../model/shop_model.dart';
import '../model/shop_update_model.dart';
import '../model/store_access_model.dart';

part 'profile_state.dart';
part 'profile_cubit.freezed.dart';

/// The partner's store and its branches (from the API), and the branch
/// they work in on this phone.
class ProfileCubit extends Cubit<ProfileState> with SessionScope<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState.initial());

  final ProfileRepository _repository;

  Future<void> load() async {
    if (state is ProfileLoading) return;
    final session = this.session;
    emit(const ProfileState.loading());
    try {
      final store = await _repository.getStore();
      if (!isCurrent(session)) return;
      if (store == null) {
        emit(const ProfileState.noStore());
        return;
      }
      final branches = await _repository.getBranches();
      final branchId = await _repository.currentBranchId(branches);
      if (!isCurrent(session)) return;
      emit(
        ProfileState.loaded(
          shop: store.shop,
          access: store.access,
          branches: branches,
          branchId: branchId,
        ),
      );
    } catch (e) {
      debugPrint('Loading the profile failed: $e');
      if (isCurrent(session)) emit(ProfileState.error(e));
    }
  }

  /// Saves the store's new details. Throws (usually an ApiException) if
  /// they couldn't be saved.
  Future<void> updateShop(ShopUpdateModel data) async {
    if (state case ProfileLoaded loaded) {
      final session = this.session;
      final shop = await _repository.updateShop(loaded.shop.id, data);
      if (isCurrent(session) && state is ProfileLoaded) {
        emit((state as ProfileLoaded).copyWith(shop: shop));
      }
    }
  }

  /// Replaces the store's logo with the picture at [path]. Throws if it
  /// couldn't be uploaded.
  Future<void> uploadLogo(String path) async {
    if (state case ProfileLoaded loaded) {
      final session = this.session;
      final logo = await _repository.uploadLogo(loaded.shop.id, path);
      if (isCurrent(session) && state is ProfileLoaded) {
        final current = state as ProfileLoaded;
        emit(current.copyWith(shop: current.shop.withLogo(logo)));
      }
    }
  }

  /// The categories the store can choose from. Throws if they couldn't be
  /// loaded.
  Future<List<BusinessCategoryModel>> businessCategories() =>
      _repository.getBusinessCategories();

  /// Makes [branchId] the branch the partner works in: the scanner checks
  /// cards there. Kept on this phone.
  Future<void> selectBranch(int branchId) async {
    if (state case ProfileLoaded loaded) {
      emit(loaded.copyWith(branchId: branchId));
      await _repository.selectBranch(branchId);
    }
  }

  /// Creates a branch (or saves the branch [branchId] when given), then
  /// reloads the store, whose setup may now be complete. Throws (usually an
  /// ApiException) if it couldn't be saved.
  Future<BranchModel> saveBranch(
    BranchInputModel input, {
    int? branchId,
  }) async {
    final session = this.session;
    final branch = branchId == null
        ? await _repository.addBranch(input)
        : await _repository.updateBranch(branchId, input);
    if (state case ProfileLoaded loaded when isCurrent(session)) {
      final branches = branchId == null
          ? [...loaded.branches, branch]
          : [for (final b in loaded.branches) b.id == branch.id ? branch : b];
      final current = await _repository.currentBranchId(branches);
      if (!isCurrent(session) || state is! ProfileLoaded) return branch;
      emit(
        (state as ProfileLoaded).copyWith(
          branches: branches,
          branchId: current,
        ),
      );
      try {
        final shop = await _repository.reloadShop();
        if (isCurrent(session) && state is ProfileLoaded) {
          emit((state as ProfileLoaded).copyWith(shop: shop));
        }
      } catch (e) {
        // The branch is saved; the setup card updates at the next load.
        debugPrint('Reloading the store failed: $e');
      }
    }
    return branch;
  }

  /// Forgets the store, e.g. on log out, so the next login loads it again.
  /// What was still loading is dropped when it arrives.
  void reset() {
    newSession();
    _repository.clear();
    emit(const ProfileState.initial());
  }
}
