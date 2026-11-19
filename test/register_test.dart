import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/confirm_email/screen/confirm_email_screen.dart';
import 'package:discount_shop/features/login/screen/login_screen.dart';
import 'package:discount_shop/features/register/screen/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/test_app.dart';

/// Types [values] into the fields: first name, last name, email, phone,
/// password, confirmation.
Future<void> _fill(WidgetTester tester, List<String> values) async {
  for (final (i, value) in values.indexed) {
    await tester.enterText(find.byType(TextFormField).at(i), value);
  }
}

const _valid = [
  'Amina',
  'Benali',
  ' amina@example.com ',
  '0555 12 34 56',
  'secret123',
  'secret123',
];

Future<void> _submit(WidgetTester tester) async {
  final button = find.text('CRÉER MON COMPTE');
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

  testWidgets('shows the translated form', (tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.register));
    await tester.pumpAndSettle();

    expect(find.text('Créez votre compte'), findsOneWidget);
    expect(find.text('Prénom *'), findsOneWidget);
    expect(find.text('Nom *'), findsOneWidget);
    expect(find.text('Adresse Email *'), findsOneWidget);
    expect(find.text('Numéro de téléphone *'), findsOneWidget);
    expect(find.text('Mot de passe *'), findsOneWidget);
    expect(find.text('Confirmez le mot de passe *'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));
    expect(find.text('CRÉER MON COMPTE'), findsOneWidget);
    expect(find.text('Vous avez déjà un compte ?'), findsOneWidget);
  });

  testWidgets('an empty form shows what is missing and sends nothing', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.register));
    await tester.pumpAndSettle();

    await _submit(tester);

    expect(find.text('Obligatoire'), findsNWidgets(6));
    expect(find.text('Corrigez les champs en rouge'), findsOneWidget);
    expect(api.calls, isEmpty);
    await waitForToasts(tester);
  });

  testWidgets('checks the email, the phone and the passwords', (tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.register));
    await tester.pumpAndSettle();

    await _fill(tester, [
      'Amina',
      'Benali',
      'amina@example',
      '12345',
      'short',
      'other',
    ]);
    await _submit(tester);

    expect(find.text('Entrez une adresse e-mail valide'), findsOneWidget);
    expect(
      find.text('Entrez un numéro algérien, ex. 0555123456'),
      findsOneWidget,
    );
    expect(find.text('Utilisez au moins 8 caractères'), findsOneWidget);
    expect(find.text('Les mots de passe ne correspondent pas'), findsOneWidget);
    expect(api.calls, isEmpty);
    await waitForToasts(tester);
  });

  testWidgets('creates the account and opens the code screen', (tester) async {
    addTearDown(tester.view.reset);
    api.answers['registerStore'] = apiResponse(201, {'challenge_id': 'c-1'});
    await tester.pumpWidget(testApp(Routes.register));
    await tester.pumpAndSettle();

    await _fill(tester, _valid);
    await _submit(tester);

    expect(api.sent('registerStore'), {
      'first_name': 'Amina',
      'last_name': 'Benali',
      'phone': '0555123456',
      'email': 'amina@example.com',
      'password': 'secret123',
      'password_confirmation': 'secret123',
      'locale': 'fr',
    });
    expect(find.byType(ConfirmEmailScreen), findsOneWidget);
    expect(find.byType(RegisterScreen), findsNothing);
    expect(
      find.textContaining('amina@example.com', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('shows the server errors in a toast and under their field', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    api.answers['registerStore'] = validationError({
      'email': 'Ce compte existe déjà.',
      'phone': 'Ce numéro est déjà utilisé.',
    });
    await tester.pumpWidget(testApp(Routes.register));
    await tester.pumpAndSettle();

    await _fill(tester, _valid);
    await _submit(tester);

    // The toast and the email field.
    expect(find.text('Ce compte existe déjà.'), findsNWidgets(2));
    expect(find.text('Ce numéro est déjà utilisé.'), findsOneWidget);
    expect(find.byType(RegisterScreen), findsOneWidget);
    await waitForToasts(tester);
    expect(find.text('Ce compte existe déjà.'), findsOneWidget);

    // Editing the email hides its error, not the phone's.
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'amina2@example.com',
    );
    await tester.pumpAndSettle();
    expect(find.text('Ce compte existe déjà.'), findsNothing);
    expect(find.text('Ce numéro est déjà utilisé.'), findsOneWidget);
  });

  testWidgets('says when the server cannot be reached', (tester) async {
    addTearDown(tester.view.reset);
    api.answers['registerStore'] = noConnection();
    await tester.pumpWidget(testApp(Routes.register));
    await tester.pumpAndSettle();

    await _fill(tester, _valid);
    await _submit(tester);

    expect(
      find.text(
        'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
      ),
      findsOneWidget,
    );
    expect(find.byType(RegisterScreen), findsOneWidget);
    await waitForToasts(tester);
  });

  testWidgets('"Se connecter" opens the login', (tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.register));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
