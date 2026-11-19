import 'package:discount_shop/core/constant/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/test_app.dart';

// The business application form ("Open my own store"); the login's
// "Become a Partner" link opens the account registration first (see
// login_screen_test.dart).
void main() {
  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    useFakeAuthApi();
    useDesignScreen();
  });

  testWidgets('shows the translated form', (tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(Routes.becomePartner));
    await tester.pumpAndSettle();

    expect(find.text('Devenir Partenaire'), findsOneWidget);
    expect(find.text("Nom de l'entreprise *"), findsOneWidget);
    // The only optional field has no asterisk.
    expect(find.text('Nombre de succursales'), findsOneWidget);
    expect(find.text('Numéro de téléphone *'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(6));
    expect(find.text('ENVOYER MA DEMANDE'), findsOneWidget);
    expect(find.text('Conditions Générales'), findsOneWidget);
  });
}
