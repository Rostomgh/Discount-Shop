import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/forgot_password/screen/forgot_password_screen.dart';
import 'package:discount_shop/features/forgot_password/screen/reset_password_screen.dart';
import 'package:discount_shop/features/login/screen/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/test_app.dart';

const _email = 'amina@example.com';

/// The reset screen as opened after a code was sent to [_email] (id r-1).
Widget _resetScreen() => testApp(
  Routes.resetPassword,
  arguments: (email: _email, challengeId: 'r-1'),
);

/// Types the code and the new password (twice), then taps the button.
Future<void> _reset(
  WidgetTester tester, {
  String code = '123456',
  String password = 'newsecret1',
  String? confirmation,
}) async {
  await tester.enterText(find.byType(TextField).at(0), code);
  await tester.enterText(find.byType(TextFormField).at(0), password);
  await tester.enterText(
    find.byType(TextFormField).at(1),
    confirmation ?? password,
  );
  final button = find.text('CHANGER MON MOT DE PASSE');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  late FakeAuthApi api;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = useFakeAuthApi();
    useDesignScreen();
  });

  group('forgot password', () {
    testWidgets('"Mot de passe oublié ?" takes the email typed on the login', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(Routes.login));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), ' $_email ');
      await tester.tap(find.text('Mot de passe oublié ?'));
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.text('Mot de passe oublié ?'), findsOneWidget);
      expect(find.text(_email), findsOneWidget);
    });

    testWidgets('checks the email before sending anything', (tester) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(Routes.forgotPassword));
      await tester.pumpAndSettle();

      await tester.tap(find.text('ENVOYER LE CODE'));
      await tester.pumpAndSettle();
      expect(find.text('Obligatoire'), findsOneWidget);
      expect(find.text('Corrigez les champs en rouge'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'amina@example');
      await tester.pumpAndSettle();
      expect(find.text('Entrez une adresse e-mail valide'), findsOneWidget);
      expect(api.calls, isEmpty);
      await waitForToasts(tester);
    });

    testWidgets('sends the code and opens the new password screen', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      api.answers['forgotPassword'] = apiResponse(200, {
        'challenge_id': 'r-1',
        'message': 'Si un compte existe, un code sera envoyé.',
      });
      await tester.pumpWidget(
        testApp(Routes.forgotPassword, arguments: _email),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('ENVOYER LE CODE'));
      await tester.pumpAndSettle();

      expect(api.sent('forgotPassword'), _email);
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(find.textContaining(_email, findRichText: true), findsOneWidget);
    });

    testWidgets('too many attempts show a toast', (tester) async {
      addTearDown(tester.view.reset);
      api.answers['forgotPassword'] = apiResponse(429, {
        'message': 'Too Many Attempts.',
      });
      await tester.pumpWidget(
        testApp(Routes.forgotPassword, arguments: _email),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('ENVOYER LE CODE'));
      await tester.pumpAndSettle();

      expect(
        find.text('Trop de tentatives. Patientez une minute puis réessayez.'),
        findsOneWidget,
      );
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('"Retour à la connexion" goes back to the login', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(Routes.forgotPassword));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Retour à la connexion'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('new password', () {
    testWidgets('shows the email, the code boxes and the password fields', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_resetScreen());
      await tester.pumpAndSettle();

      expect(find.text('Nouveau mot de passe'), findsOneWidget);
      expect(find.textContaining(_email, findRichText: true), findsOneWidget);
      expect(find.text('Code reçu par e-mail *'), findsOneWidget);
      expect(find.text('Nouveau mot de passe *'), findsOneWidget);
      expect(find.text('Confirmez le nouveau mot de passe *'), findsOneWidget);
      expect(find.textContaining('Renvoyer dans'), findsOneWidget);
    });

    testWidgets('asks for the whole code and matching passwords', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_resetScreen());
      await tester.pumpAndSettle();

      await _reset(tester, code: '123');
      expect(find.text('Saisissez le code à 6 chiffres'), findsOneWidget);
      await waitForToasts(tester);

      await _reset(tester, password: 'newsecret1', confirmation: 'other');
      expect(
        find.text('Les mots de passe ne correspondent pas'),
        findsOneWidget,
      );
      expect(find.text('Corrigez les champs en rouge'), findsOneWidget);
      expect(api.calls, isEmpty);
      await waitForToasts(tester);
    });

    testWidgets('changes the password, then opens the login with the email', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      api.answers['verify'] = apiResponse(200, {
        'message': 'Mot de passe réinitialisé.',
      });
      await tester.pumpWidget(_resetScreen());
      await tester.pumpAndSettle();

      await _reset(tester);

      final sent = api.sent('verify')! as Map<String, dynamic>;
      expect(sent['challenge_id'], 'r-1');
      expect(sent['code'], '123456');
      expect(sent['password'], 'newsecret1');
      expect(sent['password_confirmation'], 'newsecret1');
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(_email), findsOneWidget);
      expect(
        find.text('Mot de passe modifié. Connectez-vous avec le nouveau.'),
        findsOneWidget,
      );
      await waitForToasts(tester);
    });

    testWidgets('a wrong code shows the server message and clears the boxes', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      api.answers['verify'] = validationError({
        'code': 'Le code est incorrect ou a expiré.',
      });
      await tester.pumpWidget(_resetScreen());
      await tester.pumpAndSettle();

      await _reset(tester);

      expect(find.text('Le code est incorrect ou a expiré.'), findsOneWidget);
      final codeField = tester.widget<TextField>(find.byType(TextField).at(0));
      expect(codeField.controller!.text, isEmpty);
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('resend waits 60 s, then the new code is the one checked', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      api.answers['forgotPassword'] = apiResponse(200, {
        'challenge_id': 'r-2',
        'message': 'Si un compte existe, un code sera envoyé.',
      });
      api.answers['verify'] = apiResponse(200, {'message': 'OK'});
      await tester.pumpWidget(_resetScreen());
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Renvoyer'));
      await tester.pumpAndSettle();

      expect(api.sent('forgotPassword'), _email);
      expect(find.text('Un nouveau code a été envoyé'), findsOneWidget);
      expect(find.textContaining('Renvoyer dans'), findsOneWidget);
      await waitForToasts(tester);

      await _reset(tester);
      expect((api.sent('verify')! as Map)['challenge_id'], 'r-2');
      await waitForToasts(tester);
    });
  });
}
