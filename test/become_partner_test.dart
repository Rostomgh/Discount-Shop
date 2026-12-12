import 'package:discount_shop/core/constant/enums.dart';
import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/become_partner/model/store_application_model.dart';
import 'package:discount_shop/features/become_partner/screen/become_partner_screen.dart';
import 'package:discount_shop/shared/widgets/field_label.dart';
import 'package:discount_shop/shared/widgets/labeled_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/fake_become_partner_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

/// The text field labelled [label] (with " *" when required).
Finder _field(String label) => find.descendant(
  of: find.ancestor(
    of: find.descendant(
      of: find.byType(FieldLabel),
      matching: find.text(label),
    ),
    matching: find.byType(LabeledTextField),
  ),
  matching: find.byType(TextFormField),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  // The scroll takes effect at the next frame.
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Fills every field: PC Store, computing, 2 branches, its address and
/// [coordinates].
Future<void> _fill(WidgetTester tester, {String coordinates = ''}) async {
  await tester.enterText(_field("Nom de l'entreprise *"), ' PC Store ');
  await _tap(tester, find.text('Choisissez une catégorie'));
  await tester.tap(find.text('Informatique'));
  await tester.pumpAndSettle();
  await tester.enterText(_field('Nombre de succursales *'), '2');
  await tester.enterText(
    _field('Adresse du magasin *'),
    "Rue Larbi Ben M'hidi, Sidi Bel Abbès",
  );
  await tester.enterText(_field('Coordonnées GPS'), coordinates);
}

Future<void> _send(WidgetTester tester) =>
    _tap(tester, find.text('ENVOYER MA DEMANDE'));

// The business application ("Open my own store"), opened from the store
// onboarding (see onboarding_test.dart).
void main() {
  late FakeApis apis;

  /// What the form popped with.
  Object? popped;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    apis = useFakeApis();
    popped = null;
    useDesignScreen();
  });

  /// Opens the form over a page, as the onboarding does.
  Future<void> open(WidgetTester tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.home));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed<Object?>(Routes.becomePartner)
        .then((value) => popped = value);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the translated form', (tester) async {
    await open(tester);

    expect(find.text('Devenir Partenaire'), findsOneWidget);
    expect(find.text("Nom de l'entreprise *"), findsOneWidget);
    expect(find.text("Catégorie d'activité *"), findsOneWidget);
    expect(find.text('Nombre de succursales *'), findsOneWidget);
    expect(find.text('Adresse du magasin *'), findsOneWidget);
    // The only optional field has no asterisk.
    expect(find.text('Coordonnées GPS'), findsOneWidget);
    // The contact details are the account's: not asked again.
    expect(find.text('Numéro de téléphone *'), findsNothing);
    expect(find.byType(TextField), findsNWidgets(4));
    expect(
      find.textContaining('le nom, l\'email et le numéro de téléphone'),
      findsOneWidget,
    );
    expect(find.text('ENVOYER MA DEMANDE'), findsOneWidget);
    expect(find.text('Conditions Générales'), findsOneWidget);
  });

  testWidgets('checks the fields before sending', (tester) async {
    await open(tester);
    await tester.enterText(_field('Nombre de succursales *'), '0');
    // A latitude without its longitude.
    await tester.enterText(_field('Coordonnées GPS'), '35.1899');

    await _send(tester);

    expect(find.text('Corrigez les champs en rouge'), findsOneWidget);
    // Company name, category and address.
    expect(find.text('Obligatoire'), findsNWidgets(3));
    // The numbers are isolated for Arabic.
    expect(find.textContaining('Saisissez un nombre de'), findsOneWidget);
    expect(
      find.text(
        'Saisissez la latitude puis la longitude, ex. 35.1899, -0.6308',
      ),
      findsOneWidget,
    );
    expect(apis.becomePartnerApi.count('apply'), 0);
    await waitForToasts(tester);
  });

  testWidgets('sends the application and goes back with it', (tester) async {
    await open(tester);
    await _fill(tester, coordinates: '35.1899, -0.6308');

    await _send(tester);

    final sent = apis.becomePartnerApi.sent('apply')! as Map<String, dynamic>;
    expect(sent['idempotency_key'], matches(_uuid));
    expect(Map.of(sent)..remove('idempotency_key'), {
      'company_name': 'PC Store',
      'business_category_id': 1,
      'branch_count': 2,
      'address': "Rue Larbi Ben M'hidi, Sidi Bel Abbès",
      'latitude': 35.1899,
      'longitude': -0.6308,
      'terms_accepted': true,
    });
    expect(
      find.text('Demande envoyée. Vous recevrez un email après son examen.'),
      findsOneWidget,
    );
    expect(find.byType(BecomePartnerScreen), findsNothing);
    final application = popped! as StoreApplicationModel;
    expect(application.id, applicationId);
    expect(application.status, ApplicationStatus.pending);
    await waitForToasts(tester);
  });

  testWidgets('leaves out the position when none is typed', (tester) async {
    await open(tester);
    await _fill(tester);

    await _send(tester);

    final sent = apis.becomePartnerApi.sent('apply')! as Map<String, dynamic>;
    expect(sent.containsKey('latitude'), isFalse);
    expect(sent.containsKey('longitude'), isFalse);
    await waitForToasts(tester);
  });

  testWidgets('a retry sends the same key; changed details a new one', (
    tester,
  ) async {
    await open(tester);
    await _fill(tester);
    apis.becomePartnerApi.answers['apply'] = noConnection();

    await _send(tester);
    await waitForToasts(tester);
    await _send(tester);
    await waitForToasts(tester);

    String key(int call) =>
        (apis.becomePartnerApi.calls
                    .where((c) => c.method == 'apply')
                    .elementAt(call)
                    .data!
                as Map<String, dynamic>)['idempotency_key']
            as String;
    expect(key(1), key(0));

    await tester.enterText(_field('Nombre de succursales *'), '3');
    await _send(tester);
    await waitForToasts(tester);
    expect(key(2), isNot(key(0)));
    expect(find.byType(BecomePartnerScreen), findsOneWidget);
  });

  testWidgets("shows the server's errors under their fields", (tester) async {
    await open(tester);
    await _fill(tester);
    apis.becomePartnerApi.answers['apply'] = validationError({
      'company_name': 'Le nom est déjà utilisé.',
    });

    await _send(tester);

    // Under the field, and in the toast.
    expect(find.text('Le nom est déjà utilisé.'), findsNWidgets(2));
    await waitForToasts(tester);
    expect(find.text('Le nom est déjà utilisé.'), findsOneWidget);

    await tester.enterText(_field("Nom de l'entreprise *"), 'PC Store SBA');
    await tester.pump();
    expect(find.text('Le nom est déjà utilisé.'), findsNothing);
  });

  testWidgets('an account that already owns a store is told so', (
    tester,
  ) async {
    await open(tester);
    await _fill(tester);
    apis.becomePartnerApi.answers['apply'] = apiResponse(409, {
      'message': 'Ce compte possède déjà un magasin.',
    });

    await _send(tester);

    expect(find.text('Ce compte possède déjà un magasin.'), findsOneWidget);
    expect(find.byType(BecomePartnerScreen), findsOneWidget);
    await waitForToasts(tester);
  });
}
