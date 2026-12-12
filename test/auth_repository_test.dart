import 'package:discount_shop/features/auth/model/auth_repository.dart';
import 'package:discount_shop/features/auth/model/register_model.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:discount_shop/shared/utils/persist_data.dart';
import 'package:discount_shop/shared/utils/validators.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';

const _registration = RegisterModel(
  firstName: 'Amina',
  lastName: 'Benali',
  email: 'amina@example.com',
  phone: '0555123456',
  password: 'secret123',
  passwordConfirmation: 'secret123',
  locale: 'fr',
);

Matcher _apiError(ApiErrorType type) =>
    throwsA(isA<ApiException>().having((e) => e.type, 'type', type));

/// Lets the background work (revoking the token) run.
Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeAuthApi api;
  late AuthRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = FakeAuthApi();
    repository = AuthRepository(api);
  });

  group('ApiException', () {
    test('reads the first error of each field from Laravel', () {
      final error = ApiException.fromResponse(
        apiResponse(422, {
          'message': 'Le champ prénom est obligatoire. (et 1 erreur)',
          'errors': {
            'first_name': ['Le champ prénom est obligatoire.'],
            'phone': ['Numéro invalide.', 'Autre erreur.'],
          },
        }),
      );

      expect(error.type, ApiErrorType.validation);
      expect(error.fieldErrors, {
        'first_name': 'Le champ prénom est obligatoire.',
        'phone': 'Numéro invalide.',
      });
      // The precise field error, not the summary with "(and 1 more)".
      expect(error.serverMessage, 'Le champ prénom est obligatoire.');
    });

    test('sorts the statuses and the network failures', () {
      ApiErrorType typeOf(int status) =>
          ApiException.fromResponse(apiResponse(status, {'message': 'x'})).type;

      expect(typeOf(401), ApiErrorType.unauthorized);
      expect(typeOf(403), ApiErrorType.forbidden);
      expect(typeOf(404), ApiErrorType.notFound);
      expect(typeOf(429), ApiErrorType.tooManyAttempts);
      expect(typeOf(409), ApiErrorType.conflict);
      expect(typeOf(500), ApiErrorType.server);
      // E.g. the coin price isn't set yet: the server's message says so.
      expect(typeOf(503), ApiErrorType.unavailable);

      final options = RequestOptions();
      expect(
        ApiException.fromDio(noConnection()).type,
        ApiErrorType.noConnection,
      );
      expect(
        ApiException.fromDio(
          DioException.connectionTimeout(
            timeout: const Duration(seconds: 15),
            requestOptions: options,
          ),
        ).type,
        ApiErrorType.timeout,
      );
      expect(
        ApiException.fromDio(
          DioException.receiveTimeout(
            timeout: const Duration(minutes: 2),
            requestOptions: options,
          ),
        ).type,
        ApiErrorType.timeout,
      );
    });

    test('a success that is not a JSON object is an unknown error', () {
      expect(
        sendRequest(() async => apiResponse(200, '<html></html>')),
        _apiError(ApiErrorType.unknown),
      );
    });
  });

  group('AuthRepository', () {
    test('register sends the API fields and returns the code id', () async {
      api.answers['registerStore'] = apiResponse(201, {'challenge_id': 'c-1'});

      expect(await repository.register(_registration), 'c-1');
      expect(api.sent('registerStore'), {
        'first_name': 'Amina',
        'last_name': 'Benali',
        'phone': '0555123456',
        'email': 'amina@example.com',
        'password': 'secret123',
        'password_confirmation': 'secret123',
        'locale': 'fr',
      });
    });

    test('register passes on what the server refused', () async {
      api.answers['registerStore'] = validationError({
        'email': 'This account already exists.',
      });

      await expectLater(
        repository.register(_registration),
        throwsA(
          isA<ApiException>()
              .having((e) => e.type, 'type', ApiErrorType.validation)
              .having(
                (e) => e.fieldErrors['email'],
                'email error',
                'This account already exists.',
              ),
        ),
      );
    });

    test(
      'verifyEmail checks the code and keeps the partner signed in',
      () async {
        api.answers['verify'] = apiResponse(200, {
          'token': '1|abc',
          'token_type': 'Bearer',
        });

        await repository.verifyEmail(challengeId: 'c-1', code: '123456');

        final sent = api.sent('verify')! as Map<String, dynamic>;
        expect(sent['challenge_id'], 'c-1');
        expect(sent['code'], '123456');
        expect(sent['device_name'], isNotEmpty);
        expect(await PersistData.getAccessToken(), '1|abc');
        expect(await PersistData.restoreSession(), isTrue);
      },
    );

    test('resendCode returns the id of the new code', () async {
      api.answers['registrationCode'] = apiResponse(200, {
        'challenge_id': 'c-2',
        'message': 'If signup verification is pending, a code will be sent.',
      });

      expect(await repository.resendCode('amina@example.com'), 'c-2');
      expect(api.sent('registrationCode'), 'amina@example.com');
    });

    test('login sends the password as typed and saves the token', () async {
      api.answers['login'] = apiResponse(200, {
        'token': '2|xyz',
        'token_type': 'Bearer',
      });

      await repository.login(
        email: 'amina@example.com',
        password: ' pass word ',
        remember: true,
      );

      final sent = api.sent('login')! as Map<String, dynamic>;
      expect(sent['email'], 'amina@example.com');
      expect(sent['password'], ' pass word ');
      expect(sent['device_name'], isNotEmpty);
      expect(await PersistData.restoreSession(), isTrue);
      expect(await PersistData.getAccessToken(), '2|xyz');
    });

    test('a session that was not remembered ends at the next start', () async {
      api.answers['login'] = apiResponse(200, {'token': '2|xyz'});

      await repository.login(
        email: 'amina@example.com',
        password: 'secret123',
        remember: false,
      );

      expect(await PersistData.getAccessToken(), '2|xyz');
      expect(await PersistData.restoreSession(), isFalse);
      expect(await PersistData.getAccessToken(), isNull);
    });

    test('a success without a token is an error and saves nothing', () async {
      api.answers['login'] = apiResponse(200, {'token_type': 'Bearer'});

      await expectLater(
        repository.login(
          email: 'amina@example.com',
          password: 'secret123',
          remember: true,
        ),
        _apiError(ApiErrorType.unknown),
      );
      expect(await PersistData.getAccessToken(), isNull);
    });

    test('a network failure becomes a noConnection error', () async {
      api.answers['login'] = noConnection();

      await expectLater(
        repository.login(
          email: 'amina@example.com',
          password: 'secret123',
          remember: true,
        ),
        _apiError(ApiErrorType.noConnection),
      );
    });

    test('forgotPassword sends the email and returns the code id', () async {
      api.answers['forgotPassword'] = apiResponse(200, {
        'challenge_id': 'r-1',
        'message': 'If the account exists, a code will be sent.',
      });

      expect(await repository.forgotPassword('amina@example.com'), 'r-1');
      expect(api.sent('forgotPassword'), 'amina@example.com');
    });

    test('resetPassword sends the code with the new password', () async {
      api.answers['verify'] = apiResponse(200, {
        'message': 'Password reset. Please sign in again.',
      });

      await repository.resetPassword(
        challengeId: 'r-1',
        code: '123456',
        password: 'newsecret1',
        passwordConfirmation: 'newsecret1',
      );

      final sent = api.sent('verify')! as Map<String, dynamic>;
      expect(sent['challenge_id'], 'r-1');
      expect(sent['code'], '123456');
      expect(sent['password'], 'newsecret1');
      expect(sent['password_confirmation'], 'newsecret1');
      expect(sent['device_name'], isNotEmpty);
      // No session: the partner signs in with the new password.
      expect(await PersistData.getAccessToken(), isNull);
    });

    test('resetPassword passes on a wrong code', () async {
      api.answers['verify'] = validationError({
        'code': 'The code is invalid or expired.',
      });

      await expectLater(
        repository.resetPassword(
          challengeId: 'r-1',
          code: '000000',
          password: 'newsecret1',
          passwordConfirmation: 'newsecret1',
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.fieldErrors['code'],
            'code error',
            'The code is invalid or expired.',
          ),
        ),
      );
    });

    test('me reads the account from the "data" object', () async {
      api.answers['me'] = meResponse();

      final user = await repository.me();

      expect(user.id, 1);
      expect(user.fullName, 'Amina Benali');
      expect(user.initials, 'AB');
      expect(user.email, 'amina@example.com');
      expect(user.phone, '+213555123456');
      expect(user.locale, 'fr');
      expect(user.phoneVerifiedAt, isNull);
      expect(user.emailVerifiedAt, DateTime.utc(2026, 11, 17, 17, 58, 49));
    });

    test(
      'me keeps the name when the first and last names are missing',
      () async {
        api.answers['me'] = apiResponse(200, {
          'data': {
            'id': 7,
            'name': 'Administrator',
            'first_name': null,
            'last_name': null,
            'phone': null,
            'phone_verified_at': null,
            'email': 'admin@example.com',
            'locale': 'en',
            'email_verified_at': null,
          },
        });

        final user = await repository.me();
        expect(user.fullName, 'Administrator');
        expect(user.initials, 'A');
        expect(user.phone, isNull);
      },
    );

    test('me reports a refused token and an unexpected body', () async {
      api.answers['me'] = unauthenticated();
      await expectLater(repository.me(), _apiError(ApiErrorType.unauthorized));

      api.answers['me'] = apiResponse(200, {'id': 1});
      await expectLater(repository.me(), _apiError(ApiErrorType.unknown));
    });

    test(
      'logout forgets the session, keeps the settings, revokes the token',
      () async {
        FlutterSecureStorage.setMockInitialValues({
          'x-auth-token': '3|tok',
          'remember-me': 'true',
          'locale': 'ar',
        });
        api.answers['logout'] = apiResponse(200, {'message': 'Signed out.'});

        await repository.logout();
        await _settle();

        expect(await PersistData.getAccessToken(), isNull);
        expect(await PersistData.restoreSession(), isFalse);
        expect(await PersistData.readData('locale'), 'ar');
        expect(api.sent('logout'), '3|tok');
      },
    );

    test('logout works offline', () async {
      FlutterSecureStorage.setMockInitialValues({
        'x-auth-token': '3|tok',
        'remember-me': 'true',
      });
      api.answers['logout'] = noConnection();

      await repository.logout();
      await _settle();

      expect(await PersistData.getAccessToken(), isNull);
    });
  });

  group('normalizePhone', () {
    test('gives the forms the API accepts', () {
      expect(normalizePhone(' 0555 12-34.56 '), '0555123456');
      expect(normalizePhone('(0555) 12 34 56'), '0555123456');
      expect(normalizePhone('+213 555 12 34 56'), '+213555123456');
      expect(normalizePhone('00213555123456'), '+213555123456');
      // Arabic-Indic digits, as some Arabic keyboards type them, and the
      // invisible marks copied with a number from Arabic text.
      final arabicDigits = String.fromCharCodes(
        [0, 5, 5, 5, 1, 2, 3, 4, 5, 6].map((digit) => 0x0660 + digit),
      );
      expect(normalizePhone(arabicDigits), '0555123456');
      final isolated =
          '${String.fromCharCode(0x2066)}0555123456'
          '${String.fromCharCode(0x2069)}';
      expect(normalizePhone(isolated), '0555123456');
    });
  });

  group('Validators', () {
    // Returns the key itself, so the checks read the error keys.
    final validators = Validators((key) => key);

    test('phone', () {
      expect(validators.phone(''), 'field_required');
      expect(validators.phone('0555 12 34 56'), isNull);
      expect(validators.phone('+213 555 12 34 56'), isNull);
      expect(validators.phone('0055512345'), 'invalid_phone');
      expect(validators.phone('055512345'), 'invalid_phone');
      expect(validators.phone('+33612345678'), 'invalid_phone');
    });

    test('email', () {
      expect(validators.email(' '), 'field_required');
      expect(validators.email('amina@example'), 'invalid_email');
      expect(validators.email(' amina@example.com '), isNull);
    });

    test('new password and its confirmation', () {
      expect(validators.newPassword(''), 'field_required');
      expect(validators.newPassword('1234567'), 'password_too_short');
      expect(validators.newPassword('12345678'), isNull);
      // 73 bytes: more than bcrypt (and the API) takes.
      expect(validators.newPassword('a' * 73), 'password_too_long');

      final same = validators.samePassword(() => 'secret123');
      expect(same(''), 'field_required');
      expect(same('secret124'), 'passwords_dont_match');
      expect(same('secret123'), isNull);
    });
  });
}
