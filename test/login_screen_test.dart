import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/confirm_email/screen/confirm_email_screen.dart';
import 'package:discount_shop/features/login/screen/login_screen.dart';
import 'package:discount_shop/features/register/screen/register_screen.dart';
import 'package:discount_shop/shared/utils/persist_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/test_app.dart';

Future<void> _signIn(WidgetTester tester) async {
  final button = find.text('Se connecter');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
}

void main() {
  late FakeAuthApi api;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = useFakeAuthApi();
  });

  testWidgets('shows the translated login texts', (tester) async {
    useDesignScreen();
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();

    expect(find.text('Bon retour,\nPartenaire'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(find.text('Adresse Email'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  // Android can draw the first frame before the screen has a size, which
  // makes every ScreenUtil value 0. The login screen must survive that.
  testWidgets('survives a first frame with a zero-size screen', (tester) async {
    tester.view.physicalSize = Size.zero;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();

    useDesignScreen();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('an empty form shows what is missing and sends nothing', (
    tester,
  ) async {
    useDesignScreen();
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();

    await _signIn(tester);

    expect(find.text('Obligatoire'), findsNWidgets(2));
    expect(find.text('Corrigez les champs en rouge'), findsOneWidget);
    expect(api.calls, isEmpty);
    await waitForToasts(tester);
  });

  testWidgets('signs in, opens the app and remembers the session', (
    tester,
  ) async {
    useDesignScreen();
    addTearDown(tester.view.reset);
    api.answers['login'] = apiResponse(200, {
      'token': '7|tok',
      'token_type': 'Bearer',
    });
    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();

    await _fill(tester, ' amina@example.com ', 'secret123');
    await tester.tap(find.text('Se souvenir'));
    await tester.pump();
    await _signIn(tester);

    final sent = api.sent('login')! as Map<String, dynamic>;
    expect(sent['email'], 'amina@example.com');
    expect(sent['password'], 'secret123');
    expect(sent['device_name'], isNotEmpty);
    expect(find.text('home'), findsOneWidget);
    expect(await PersistData.restoreSession(), isTrue);
  });

  testWidgets('without "remember me" the session ends at the next start', (
    tester,
  ) async {
    useDesignScreen();
    addTearDown(tester.view.reset);
    api.answers['login'] = apiResponse(200, {'token': '7|tok'});
    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();

    await _fill(tester, 'amina@example.com', 'secret123');
    await _signIn(tester);

    expect(find.text('home'), findsOneWidget);
    expect(await PersistData.restoreSession(), isFalse);
  });

  testWidgets('wrong credentials show the server message', (tester) async {
    useDesignScreen();
    addTearDown(tester.view.reset);
    api.answers['login'] = validationError({
      'email': 'Identifiants invalides.',
    });
    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();

    await _fill(tester, 'amina@example.com', 'wrong-password');
    await _signIn(tester);

    expect(find.text('Identifiants invalides.'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(await PersistData.getAccessToken(), isNull);
    await waitForToasts(tester);
  });

  testWidgets('server and network failures have their own toasts', (
    tester,
  ) async {
    useDesignScreen();
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();
    await _fill(tester, 'amina@example.com', 'secret123');

    api.answers['login'] = noConnection();
    await _signIn(tester);
    expect(
      find.text(
        'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
      ),
      findsOneWidget,
    );
    await waitForToasts(tester);

    api.answers['login'] = apiResponse(500, {'message': 'SQLSTATE[08006]...'});
    await _signIn(tester);
    // The technical text stays hidden.
    expect(find.textContaining('SQLSTATE'), findsNothing);
    expect(
      find.text('Le serveur a rencontré un problème. Réessayez plus tard.'),
      findsOneWidget,
    );
    await waitForToasts(tester);

    api.answers['login'] = apiResponse(429, {'message': 'Too Many Attempts.'});
    await _signIn(tester);
    expect(
      find.text('Trop de tentatives. Patientez une minute puis réessayez.'),
      findsOneWidget,
    );
    await waitForToasts(tester);
  });

  // An account that left before confirming its email can't sign in ("invalid
  // credentials") until it does: the login offers a new code.
  group('an email not confirmed yet', () {
    final newCode = find.text('Recevoir un nouveau code');

    /// Signs in with [email] and a password the API refuses.
    Future<void> refused(
      WidgetTester tester, {
      String email = 'amina@example.com',
    }) async {
      useDesignScreen();
      addTearDown(tester.view.reset);
      api.answers['login'] = validationError({
        'email': 'Identifiants invalides.',
      });
      await tester.pumpWidget(testApp(Routes.login));
      await tester.pumpAndSettle();
      await _fill(tester, email, 'secret123');
      await _signIn(tester);
      await waitForToasts(tester);
    }

    Future<void> askNewCode(WidgetTester tester) async {
      await tester.ensureVisible(newCode);
      await tester.pumpAndSettle();
      await tester.tap(newCode);
      await tester.pumpAndSettle();
    }

    testWidgets('the link appears once the credentials are refused', (
      tester,
    ) async {
      useDesignScreen();
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(Routes.login));
      await tester.pumpAndSettle();
      expect(newCode, findsNothing);

      // Not for a connection problem.
      await _fill(tester, 'amina@example.com', 'secret123');
      api.answers['login'] = noConnection();
      await _signIn(tester);
      await waitForToasts(tester);
      expect(newCode, findsNothing);

      api.answers['login'] = validationError({
        'email': 'Identifiants invalides.',
      });
      await _signIn(tester);
      await waitForToasts(tester);
      expect(find.text('Email pas encore confirmé ?'), findsOneWidget);
      expect(newCode, findsOneWidget);
    });

    testWidgets('sends a new code and opens the confirmation with it', (
      tester,
    ) async {
      await refused(tester);
      api.answers['registrationCode'] = apiResponse(200, {
        'challenge_id': 'c-2',
        'message': 'If signup verification is pending, a code will be sent.',
      });

      await askNewCode(tester);

      expect(api.sent('registrationCode'), 'amina@example.com');
      expect(
        find.text(
          'Si ce compte attend sa confirmation, un nouveau code a été '
          'envoyé à son email.',
        ),
        findsOneWidget,
      );
      expect(find.byType(ConfirmEmailScreen), findsOneWidget);
      expect(
        find.textContaining('amina@example.com', findRichText: true),
        findsOneWidget,
      );

      // The code typed there goes with the new code's id.
      api.answers['verify'] = apiResponse(200, {
        'token': '1|abc',
        'token_type': 'Bearer',
      });
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONFIRMER'));
      await tester.pumpAndSettle();
      final verify = api.sent('verify')! as Map<String, dynamic>;
      expect(verify['challenge_id'], 'c-2');
      expect(verify['code'], '123456');
      await waitForToasts(tester);
    });

    testWidgets('a wrong email is said before anything is sent', (
      tester,
    ) async {
      await refused(tester);
      await tester.enterText(find.byType(TextFormField).at(0), 'amina@');

      await askNewCode(tester);

      expect(find.text('Entrez une adresse e-mail valide'), findsOneWidget);
      expect(api.calls.where((c) => c.method == 'registrationCode'), isEmpty);
      expect(find.byType(ConfirmEmailScreen), findsNothing);
      await waitForToasts(tester);
    });

    testWidgets('a failed request stays on the login and says why', (
      tester,
    ) async {
      await refused(tester);
      api.answers['registrationCode'] = noConnection();

      await askNewCode(tester);

      expect(
        find.text(
          'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
        ),
        findsOneWidget,
      );
      expect(find.byType(ConfirmEmailScreen), findsNothing);
      // It can be asked again.
      expect(newCode, findsOneWidget);
      await waitForToasts(tester);
    });
  });

  testWidgets('"Devenir Partenaire" opens the account registration', (
    tester,
  ) async {
    useDesignScreen();
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.login));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Devenir Partenaire'));
    await tester.tap(find.text('Devenir Partenaire'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
  });
}
