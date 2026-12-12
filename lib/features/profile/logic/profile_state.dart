part of 'profile_cubit.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState.initial() = ProfileInitial;
  const factory ProfileState.loading() = ProfileLoading;

  /// [branchId] is the branch the partner works in on this phone (null
  /// when the store has no active branch yet).
  const factory ProfileState.loaded({
    required ShopModel shop,
    required StoreAccessModel access,
    required List<BranchModel> branches,
    int? branchId,
  }) = ProfileLoaded;

  /// The account has no store yet: its application isn't approved.
  const factory ProfileState.noStore() = ProfileNoStore;

  /// Usually an ApiException.
  const factory ProfileState.error(Object error) = ProfileError;
}
