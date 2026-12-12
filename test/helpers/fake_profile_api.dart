import 'package:discount_shop/features/profile/model/profile_api.dart';
import 'package:dio/dio.dart';

import 'fake_auth_api.dart';

/// A [ProfileApi] that answers from [answers] (by method name: a [Response],
/// or a [DioException] to throw) and keeps what each call sent. Starts with
/// the store "PC Store - SBA", owned by the partner, and its branches, as
/// the API answers them.
class FakeProfileApi implements ProfileApi {
  FakeProfileApi() {
    answers
      ..['storeContext'] = storeContextResponse()
      ..['shop'] = shopResponse()
      ..['businessCategories'] = categoriesResponse()
      ..['branches'] = branchesResponse();
  }

  final Map<String, Object> answers = {};
  final List<({String method, Object? data})> calls = [];

  /// What the last call to [method] sent.
  Object? sent(String method) =>
      calls.lastWhere((call) => call.method == method).data;

  int count(String method) =>
      calls.where((call) => call.method == method).length;

  Future<Response<dynamic>> _answer(String method, Object? data) async {
    calls.add((method: method, data: data));
    final answer = answers[method];
    if (answer is DioException) throw answer;
    if (answer is Response<dynamic>) return answer;
    throw StateError('No answer set for $method');
  }

  @override
  Future<Response<dynamic>> storeContext() => _answer('storeContext', null);

  @override
  Future<Response<dynamic>> shop(int id) => _answer('shop', id);

  @override
  Future<Response<dynamic>> updateShop(int id, Map<String, dynamic> data) =>
      _answer('updateShop', (id: id, data: data));

  @override
  Future<Response<dynamic>> uploadLogo(int id, String path) =>
      _answer('uploadLogo', (id: id, path: path));

  @override
  Future<Response<dynamic>> businessCategories(int page) =>
      _answer('businessCategories', page);

  @override
  Future<Response<dynamic>> branches(int shop, int page) =>
      _answer('branches', page);

  @override
  Future<Response<dynamic>> addBranch(int shop, Map<String, dynamic> data) =>
      _answer('addBranch', data);

  @override
  Future<Response<dynamic>> updateBranch(
    int shop,
    int branch,
    Map<String, dynamic> data,
  ) => _answer('updateBranch', (id: branch, data: data));
}

/// GET store/context for a partner who owns store 1 (with every permission
/// unless [permissions] says otherwise).
Response<dynamic> storeContextResponse({
  bool owner = true,
  List<String> permissions = const [
    'manage_profile',
    'manage_products',
    'manage_offers',
    'manage_branches',
    'manage_staff',
    'view_history',
    'redeem',
    'cancel_redemptions',
  ],
}) => apiResponse(200, {
  'data': [
    {
      'id': 1,
      'name': 'PC Store - SBA',
      'status': 'active',
      'owner': owner,
      'permissions': permissions,
      'branch_scope': owner ? 'all' : 'assigned',
      'branch_ids': <int>[],
    },
  ],
  'pagination': {
    'current_page': 1,
    'per_page': 20,
    'total': 1,
    'total_pages': 1,
  },
});

/// GET store/context for a partner without a store.
Response<dynamic> noStoreResponse() => apiResponse(200, {
  'data': <Object>[],
  'pagination': {
    'current_page': 1,
    'per_page': 20,
    'total': 0,
    'total_pages': 1,
  },
});

/// The store as GET or PUT store/shops/1 answers it, right after approval
/// (no phone, email, website or logo yet) unless told otherwise.
Response<dynamic> shopResponse({
  String name = 'PC Store - SBA',
  String? description,
  String? publicPhone,
  String? publicEmail,
  String? website,
  Map<String, dynamic>? category = const {'id': 1, 'name': 'Informatique'},
  Map<String, dynamic>? logo,
  String status = 'active',
  List<String> missing = const ['public_phone', 'active_branch'],
}) => apiResponse(200, {
  'data': {
    'id': 1,
    'name': name,
    'description': description,
    'business_category': category,
    'public_phone': publicPhone,
    'public_email': publicEmail,
    'website': website,
    'logo': logo,
    'images': <Object>[],
    'owner_id': 1,
    'status': status,
    'business_category_id': category?['id'],
    'declared_branch_count': 2,
    'setup': {
      'profile_complete': !missing.contains('public_phone'),
      'has_active_branch': !missing.contains('active_branch'),
      'is_public': missing.isEmpty && status == 'active',
      'missing': missing,
      'first_branch_prefill': {
        'name': name,
        'address': "Rue Larbi Ben M'hidi, Sidi Bel Abbes",
        'wilaya': null,
        'latitude': null,
        'longitude': null,
        'opening_hours': null,
      },
    },
  },
});

/// GET business-categories, one page.
Response<dynamic> categoriesResponse() => apiResponse(200, {
  'data': [
    {'id': 1, 'name': 'Informatique', 'active': true},
    {'id': 2, 'name': 'Restauration', 'active': true},
    {'id': 3, 'name': 'Mode', 'active': true},
  ],
  'pagination': {
    'current_page': 1,
    'per_page': 20,
    'total': 3,
    'total_pages': 1,
  },
});

/// A branch of store 1 as the API answers it (active unless told
/// otherwise).
Map<String, dynamic> branchJson({
  int id = 1,
  String name = 'Sidi Bel Abbès - Centre',
  String address = "Rue Larbi Ben M'hidi",
  String wilaya = 'Sidi Bel Abbès',
  String latitude = '35.1899000',
  String longitude = '-0.6309000',
  bool active = true,
}) => {
  'id': id,
  'shop_id': 1,
  'name': name,
  'address': address,
  'wilaya': wilaya,
  'latitude': latitude,
  'longitude': longitude,
  'opening_hours': null,
  'active': active,
};

/// GET store/shops/1/branches: [branches], else two active branches and an
/// inactive one.
Response<dynamic> branchesResponse([List<Map<String, dynamic>>? branches]) {
  final data =
      branches ??
      [
        branchJson(),
        branchJson(
          id: 2,
          name: 'Oran - Akid Lotfi',
          address: 'Boulevard Akid Lotfi',
          wilaya: 'Oran',
          latitude: '35.7091000',
          longitude: '-0.5947000',
        ),
        branchJson(
          id: 3,
          name: 'Tlemcen - Imama',
          address: 'Cité Imama',
          wilaya: 'Tlemcen',
          latitude: '34.8781000',
          longitude: '-1.3305000',
          active: false,
        ),
      ];
  return apiResponse(200, {
    'data': data,
    'pagination': {
      'current_page': 1,
      'per_page': 20,
      'total': data.length,
      'total_pages': 1,
    },
  });
}
