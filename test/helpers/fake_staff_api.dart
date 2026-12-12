import 'package:discount_shop/features/staff/model/staff_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';
import 'fake_auth_api.dart';

/// A [StaffApi] that answers from [answers] (see [FakeApi]). Starts with
/// the staff of [defaultStaff]; adding someone answers them as pending,
/// and a change answers the member with what was sent.
class FakeStaffApi with FakeApi implements StaffApi {
  FakeStaffApi() {
    answers
      ..['staff'] = staffResponse()
      ..['add'] = (Object? data) {
        final sent = data! as Map<String, dynamic>;
        return dataResponse(
          staffJson(
            userId: 20,
            name: sent['name'] as String,
            email: sent['email'] as String,
            status: 'pending',
            permissions: (sent['permissions'] as List).cast<String>(),
            branchIds: (sent['branch_ids'] as List).cast<int>(),
          ),
          status: 201,
        );
      }
      ..['update'] = (Object? call) {
        final (:user, :data) = call! as ({int user, Map<String, dynamic> data});
        final member = defaultStaff().firstWhere(
          (member) => member['user_id'] == user,
          orElse: () => staffJson(userId: user),
        );
        // Changing a revoked member gives their access back.
        final status = member['status'] == 'revoked'
            ? 'active'
            : member['status'];
        return dataResponse({
          ...member,
          'permissions': data['permissions'],
          'branch_ids': data['branch_ids'],
          'status': status,
          'active': status == 'active',
        });
      }
      ..['revoke'] = apiResponse(200, {'message': 'Accès au magasin retiré.'});
  }

  @override
  Future<Response<dynamic>> staff(int shop, int page) => answer('staff', page);

  @override
  Future<Response<dynamic>> add(int shop, Map<String, dynamic> data) =>
      answer('add', data);

  @override
  Future<Response<dynamic>> update(
    int shop,
    int user,
    Map<String, dynamic> data,
  ) => answer('update', (user: user, data: data));

  @override
  Future<Response<dynamic>> revoke(int shop, int user) =>
      answer('revoke', user);
}

/// A staff member of store 1 as the API answers it: Karim Haddad, a
/// cashier in branch 1, unless told otherwise.
Map<String, dynamic> staffJson({
  int userId = 7,
  String name = 'Karim Haddad',
  String email = 'karim@example.com',
  String status = 'active',
  List<String> permissions = const ['redeem', 'view_history'],
  List<int> branchIds = const [1],
}) => {
  'id': userId + 100,
  'shop_id': 1,
  'user_id': userId,
  'permissions': permissions,
  'branch_ids': branchIds,
  'active': status == 'active',
  'status': status,
  'created_at': '2026-11-20T09:00:00.000000Z',
  'updated_at': '2026-11-20T09:00:00.000000Z',
  'user': {
    'id': userId,
    'name': name,
    'email': email,
    'email_verified_at': status == 'pending'
        ? null
        : '2026-11-20T09:00:00.000000Z',
  },
};

/// Karim (active), Sara (not signed up yet) and Yacine (access removed).
List<Map<String, dynamic>> defaultStaff() => [
  staffJson(),
  staffJson(
    userId: 8,
    name: 'Sara Meziane',
    email: 'sara@example.com',
    status: 'pending',
    permissions: ['redeem'],
    branchIds: [2],
  ),
  staffJson(
    userId: 9,
    name: 'Yacine Belkacem',
    email: 'yacine@example.com',
    status: 'revoked',
  ),
];

/// GET store/shops/1/staff: [members], else [defaultStaff].
Response<dynamic> staffResponse([List<Map<String, dynamic>>? members]) =>
    pageResponse(members ?? defaultStaff());
