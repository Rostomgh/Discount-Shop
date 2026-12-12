import 'package:discount_shop/features/become_partner/screen/become_partner_screen.dart';
import 'package:discount_shop/features/become_partner/screen/onboarding_screen.dart';
import 'package:discount_shop/features/home/logic/home_cubit.dart';
import 'package:discount_shop/features/home/screen/home_screen.dart';
import 'package:discount_shop/features/login/screen/login_screen.dart';
import 'package:discount_shop/features/navigation/screen/navigation_screen.dart';
import 'package:discount_shop/features/navigation/widget/app_nav_bar.dart';
import 'package:discount_shop/features/profile/logic/profile_cubit.dart';
import 'package:discount_shop/features/support/screen/support_screen.dart';
import 'package:discount_shop/shared/widgets/field_label.dart';
import 'package:discount_shop/shared/widgets/labeled_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/fake_become_partner_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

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

// What an account without a store sees instead of the tabs (the API's
// store onboarding), until a store gives it access.
void main() {
  late FakeApis apis;
  late AppCubits cubits;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'x-auth-token': '5|tok',
      'remember-me': 'true',
    });
    apis = useFakeApis();
    apis.profileApi.answers['storeContext'] = noStoreResponse();
    cubits = AppCubits(apis);
    useDesignScreen();
  });

  Future<void> open(WidgetTester tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(storeApp(cubits, home: const NavigationScreen()));
    await tester.pumpAndSettle();
  }

  /// A store gave the account access: the onboarding says so, and the
  /// store context now has the store.
  void grantAccess() {
    apis.becomePartnerApi.answers['onboarding'] = onboardingResponse(
      hasStoreAccess: true,
    );
    apis.profileApi.answers['storeContext'] = storeContextResponse();
  }

  testWidgets('an account without a store sees the onboarding', (tester) async {
    await open(tester);

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(AppNavBar), findsNothing);
    expect(find.text('Bienvenue, Amina !'), findsOneWidget);
    expect(find.text('Ouvrir mon magasin'), findsOneWidget);
    expect(find.text('ENVOYER UNE DEMANDE'), findsOneWidget);
    expect(find.text('Travailler dans un magasin'), findsOneWidget);
    // The email a store owner adds to their staff.
    expect(find.text('amina@example.com'), findsOneWidget);
    expect(apis.becomePartnerApi.count('onboarding'), 1);
  });

  testWidgets('the support can be written to without a store', (tester) async {
    await open(tester);

    await _tap(tester, find.text('Contacter le support', skipOffstage: false));

    expect(find.byType(SupportScreen), findsOneWidget);
    expect(find.text('Logo du magasin'), findsOneWidget);
    expect(apis.supportApi.count('requests'), 1);
  });

  testWidgets('an application under review is shown, and no second one '
      'is offered', (tester) async {
    apis.becomePartnerApi.answers['onboarding'] = onboardingResponse(
      applicationStatus: 'pending',
    );
    await open(tester);

    expect(find.text("Demande en cours d'examen"), findsOneWidget);
    expect(find.text('Ouvrir mon magasin'), findsNothing);
    expect(find.text('ENVOYER UNE DEMANDE'), findsNothing);
    expect(find.text('Travailler dans un magasin'), findsOneWidget);
  });

  testWidgets('a refused application shows why, and a new one can be sent', (
    tester,
  ) async {
    apis.becomePartnerApi.answers['onboarding'] = onboardingResponse(
      applicationStatus: 'rejected',
      reason: 'Le registre de commerce est illisible.',
    );
    await open(tester);

    expect(find.text('Demande non acceptée'), findsOneWidget);
    expect(find.text('Le registre de commerce est illisible.'), findsOneWidget);
    expect(find.text('ENVOYER UNE NOUVELLE DEMANDE'), findsOneWidget);

    await _tap(tester, find.text('ENVOYER UNE NOUVELLE DEMANDE'));
    expect(find.byType(BecomePartnerScreen), findsOneWidget);
  });

  testWidgets('a sent application is then shown under review', (tester) async {
    await open(tester);
    await _tap(tester, find.text('ENVOYER UNE DEMANDE'));

    await tester.enterText(_field("Nom de l'entreprise *"), 'PC Store');
    await _tap(tester, find.text('Choisissez une catégorie'));
    await tester.tap(find.text('Informatique'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Adresse du magasin *'), 'Rue Larbi');
    await _tap(tester, find.text('ENVOYER MA DEMANDE'));

    expect(find.byType(BecomePartnerScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text("Demande en cours d'examen"), findsOneWidget);
    expect(find.text('ENVOYER UNE DEMANDE'), findsNothing);
    await waitForToasts(tester);
  });

  testWidgets('"Vérifier à nouveau" says when there is still no store', (
    tester,
  ) async {
    await open(tester);

    await _tap(tester, find.text('Vérifier à nouveau'));

    expect(apis.becomePartnerApi.count('onboarding'), 2);
    expect(find.text("Pas encore d'accès à un magasin."), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await waitForToasts(tester);
  });

  testWidgets('once a store gives access, the tabs open with its data', (
    tester,
  ) async {
    await open(tester);
    // Loaded at start, when there was no store.
    expect(cubits.home.state, isA<HomeError>());

    grantAccess();
    await _tap(tester, find.text('Vérifier à nouveau'));

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(AppNavBar), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(cubits.profile.state, isA<ProfileLoaded>());
    // The products are loaded again, for the store.
    expect(cubits.home.state, isA<HomeLoaded>());
    expect(find.text('Clavier mécanique RGB'), findsOneWidget);
  });

  testWidgets('coming back to the app checks again', (tester) async {
    await open(tester);
    grantAccess();

    // To the background and back, in the order the platform reports it.
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(apis.becomePartnerApi.count('onboarding'), 2);
    expect(find.byType(AppNavBar), findsOneWidget);
    expect(cubits.profile.state, isA<ProfileLoaded>());
  });

  testWidgets('an onboarding that could not load can be loaded again', (
    tester,
  ) async {
    apis.becomePartnerApi.answers['onboarding'] = noConnection();
    await open(tester);

    expect(
      find.text('Impossible de vérifier votre accès à un magasin'),
      findsOneWidget,
    );

    apis.becomePartnerApi.answers['onboarding'] = onboardingResponse();
    await _tap(tester, find.text('Réessayer'));

    expect(find.text('Ouvrir mon magasin'), findsOneWidget);
  });

  testWidgets('logging out from the onboarding goes back to the login', (
    tester,
  ) async {
    await open(tester);
    final storeCalls = apis.profileApi.count('storeContext');

    // Under the cards, a little below the bottom of the screen.
    await _tap(tester, find.text('Déconnexion', skipOffstage: false));
    // The dialog's button.
    await tester.tap(find.text('Déconnexion').last);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(cubits.profile.state, isA<ProfileInitial>());
    // Nothing of the previous account loads again while leaving.
    expect(apis.profileApi.count('storeContext'), storeCalls);
    expect(apis.becomePartnerApi.count('onboarding'), 1);
  });
}
