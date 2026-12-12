import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../../shared/utils/persist_data.dart';
import 'branch_model.dart';
import 'business_category_model.dart';
import 'profile_api.dart';
import 'shop_model.dart';
import 'shop_update_model.dart';
import 'store_access_model.dart';

/// The partner's store and what they may do with it.
typedef StoreProfile = ({ShopModel shop, StoreAccessModel access});

/// The partner's store, from the API. It is also the store the other
/// features work with: they ask it for [shopId] and [branchId]. Every
/// method throws an ApiException when the API refuses or can't be reached.
class ProfileRepository {
  ProfileRepository(this._api);

  final ProfileApi _api;

  /// Loaded once: they rarely change.
  List<BusinessCategoryModel>? _categories;

  /// The store being used and its branches, kept until [clear].
  StoreAccessModel? _access;
  List<BranchModel>? _branches;
  int? _branchId;

  /// Changed by [clear]: what a call sent before it answers is not kept,
  /// so the previous partner's store can't come back.
  int _generation = 0;

  /// The store context request being sent. The features that need the
  /// store while it loads (at start: the profile, the products and the
  /// discounts) share it instead of sending one each.
  Future<StoreAccessModel?>? _accessRequest;

  /// The store the partner owns, else the first one they work at; null
  /// when they have none yet (its application isn't approved).
  Future<StoreProfile?> getStore() async {
    final access = await _loadAccess();
    if (access == null) return null;
    final body = await sendRequest(() => _api.shop(access.shopId));
    return (shop: _shop(body), access: access);
  }

  /// Loads the store context, or joins the request already being sent.
  Future<StoreAccessModel?> _loadAccess() {
    if (_accessRequest case final request?) return request;
    final request = _requestAccess();
    _accessRequest = request;
    request.whenComplete(() {
      if (identical(_accessRequest, request)) _accessRequest = null;
    }).ignore();
    return request;
  }

  Future<StoreAccessModel?> _requestAccess() async {
    final generation = _generation;
    final context = await sendRequest(_api.storeContext);
    final stores = (context['data'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(StoreAccessModel.fromJson)
        .toList();
    final access =
        stores.where((store) => store.owner).firstOrNull ?? stores.firstOrNull;
    if (generation != _generation) return access;
    if (access?.shopId != _access?.shopId) {
      _branches = null;
      _branchId = null;
    }
    return _access = access;
  }

  /// The store being used and the partner's permissions there. Throws an
  /// ApiException of type noStore when the account has no store.
  Future<StoreAccessModel> access() async {
    final access = _access ?? await _loadAccess();
    if (access == null) throw const ApiException(ApiErrorType.noStore);
    return access;
  }

  /// The id of the store being used; see [access].
  Future<int> shopId() async => (await access()).shopId;

  /// Saves the store's details and returns the store as the API saved it.
  Future<ShopModel> updateShop(int shopId, ShopUpdateModel data) async {
    final body = await sendRequest(
      () => _api.updateShop(shopId, data.toJson()),
    );
    return _shop(body);
  }

  /// The store as it is now, e.g. after a branch was added (its setup
  /// changes).
  Future<ShopModel> reloadShop() async {
    final id = await shopId();
    return _shop(await sendRequest(() => _api.shop(id)));
  }

  /// Replaces the store's logo with the picture at [path].
  Future<ShopImage> uploadLogo(int shopId, String path) async {
    final body = await sendRequest(() => _api.uploadLogo(shopId, path));
    return ShopImage.fromJson(dataObject(body));
  }

  /// Every active business category, page after page.
  Future<List<BusinessCategoryModel>> getBusinessCategories() async {
    if (_categories case final categories?) return categories;
    return _categories = await Paginated.all(
      (page) async => Paginated.fromJson(
        await sendRequest(() => _api.businessCategories(page)),
        BusinessCategoryModel.fromJson,
      ),
    );
  }

  /// The branches the partner may work in: every branch for the owner, the
  /// assigned ones for staff.
  Future<List<BranchModel>> getBranches() async {
    final generation = _generation;
    final id = await shopId();
    final branches = await Paginated.all(
      (page) async => Paginated.fromJson(
        await sendRequest(() => _api.branches(id, page)),
        BranchModel.fromJson,
      ),
    );
    if (generation == _generation) _branches = branches;
    return branches;
  }

  /// The branch chosen on this phone (see [selectBranch]) when it is still
  /// one of [branches] and active, else the first active branch; null when
  /// there is none.
  Future<int?> currentBranchId(List<BranchModel> branches) async {
    final generation = _generation;
    final saved = _branchId ?? await PersistData.getBranchId();
    final active = branches.where((branch) => branch.active);
    final id =
        (active.where((branch) => branch.id == saved).firstOrNull ??
                active.firstOrNull)
            ?.id;
    if (generation == _generation) _branchId = id;
    return id;
  }

  /// The branch cards are checked and offers redeemed in. Throws an
  /// ApiException of type noBranch when the store has no active branch.
  Future<int> branchId() async {
    final id = await currentBranchId(_branches ?? await getBranches());
    if (id == null) throw const ApiException(ApiErrorType.noBranch);
    return id;
  }

  /// Makes [id] the branch the partner works in, on this phone.
  Future<void> selectBranch(int id) async {
    _branchId = id;
    await PersistData.saveBranchId(id);
  }

  /// Creates a branch and returns it as the API saved it.
  Future<BranchModel> addBranch(BranchInputModel input) async {
    final generation = _generation;
    final id = await shopId();
    final body = await sendRequest(() => _api.addBranch(id, input.toJson()));
    final branch = BranchModel.fromJson(dataObject(body));
    if (generation == _generation) _branches = [...?_branches, branch];
    return branch;
  }

  /// Saves a branch's new details and returns it as the API saved it.
  Future<BranchModel> updateBranch(int branchId, BranchInputModel input) async {
    final generation = _generation;
    final id = await shopId();
    final body = await sendRequest(
      () => _api.updateBranch(id, branchId, input.toJson()),
    );
    final branch = BranchModel.fromJson(dataObject(body));
    if (generation == _generation && _branches != null) {
      _branches = [
        for (final old in _branches!) old.id == branch.id ? branch : old,
      ];
    }
    return branch;
  }

  /// Forgets the store, e.g. on log out, so the next partner gets theirs.
  void clear() {
    _generation++;
    _accessRequest = null;
    _access = null;
    _branches = null;
    _branchId = null;
  }

  static ShopModel _shop(Map<String, dynamic> body) =>
      ShopModel.fromJson(dataObject(body));
}
