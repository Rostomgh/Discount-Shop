import 'package:discount_shop/features/auth/model/auth_repository.dart';
import 'package:discount_shop/logic/user_cubit/user_cubit.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:discount_shop/shared/utils/persist_data.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';

void main() {
  late FakeAuthApi api;
  late UserCubit cubit;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'x-auth-token': '5|tok',
      'remember-me': 'true',
    });
    api = FakeAuthApi()
      ..answers['logout'] = apiResponse(200, {'message': 'Signed out.'});
    cubit = UserCubit(AuthRepository(api));
  });

  tearDown(() => cubit.close());

  test('load reads the account with the saved token', () async {
    api.answers['me'] = meResponse();

    final states = <UserState>[];
    final subscription = cubit.stream.listen(states.add);
    await cubit.load();
    // The stream delivers the last state a moment later.
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    expect(states, [const UserState.loading(), isA<UserLoaded>()]);
    expect((cubit.state as UserLoaded).user.fullName, 'Amina Benali');
    expect(await PersistData.getAccessToken(), '5|tok');
  });

  test(
    'a refused token signs the partner out and forgets the session',
    () async {
      api.answers['me'] = unauthenticated();

      await cubit.load();

      final state = cubit.state as UserSignedOut;
      expect(state.error!.type, ApiErrorType.unauthorized);
      expect(await PersistData.getAccessToken(), isNull);
    },
  );

  test('a suspended account is signed out too', () async {
    api.answers['me'] = apiResponse(403, {'message': 'Compte suspendu.'});

    await cubit.load();

    final state = cubit.state as UserSignedOut;
    expect(state.error!.serverMessage, 'Compte suspendu.');
    expect(await PersistData.getAccessToken(), isNull);
  });

  test('no connection keeps the session to retry later', () async {
    api.answers['me'] = noConnection();

    await cubit.load();

    expect(cubit.state, isA<UserError>());
    expect(await PersistData.getAccessToken(), '5|tok');
  });

  test('signOut forgets the session and revokes the token', () async {
    await cubit.signOut();
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, const UserState.signedOut());
    expect(await PersistData.getAccessToken(), isNull);
    expect(api.sent('logout'), '5|tok');
  });
}
