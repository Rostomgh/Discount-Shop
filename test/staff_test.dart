import 'package:discount_shop/features/profile/screen/profile_screen.dart';
import 'package:discount_shop/features/staff/screen/staff_member_screen.dart';
import 'package:discount_shop/features/staff/screen/staff_screen.dart';
import 'package:discount_shop/shared/widgets/field_label.dart';
import 'package:discount_shop/shared/widgets/labeled_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/fake_staff_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

/// The profile tab with the app's cubits and routes, once loaded.
Future<AppCubits> _openProfile(WidgetTester tester, FakeApis apis) async {
  addTearDown(tester.view.reset);
  final cubits = AppCubits(apis);
  await tester.pumpWidget(
    storeApp(cubits, home: const Scaffold(body: ProfileScreen())),
  );
  await tester.pumpAndSettle();
  return cubits;
}

/// Taps [finder], scrolled into view first.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The staff list, opened from the profile tab.
Future<void> _openStaff(WidgetTester tester, FakeApis apis) async {
  await _openProfile(tester, apis);
  await _tap(tester, find.text('Employés'));
  expect(find.byType(StaffScreen), findsOneWidget);
}

/// The form of [name], opened from the staff list (a new member's when
/// null).
Future<void> _openMember(
  WidgetTester tester,
  FakeApis apis, [
  String? name,
]) async {
  await _openStaff(tester, apis);
  await _tap(tester, find.text(name ?? 'AJOUTER UN EMPLOYÉ'));
  expect(find.byType(StaffMemberScreen), findsOneWidget);
}

/// The text field under the label [label] (as shown, with " *" if needed).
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

/// Whether the permission [title] is ticked.
bool _ticked(WidgetTester tester, String title) => tester
    .widget<CheckboxListTile>(
      find.ancestor(
        of: find.text(title),
        matching: find.byType(CheckboxListTile),
      ),
    )
    .value!;

/// Types a new member's name and email.
Future<void> _fillNewMember(WidgetTester tester) async {
  await tester.enterText(_field('Nom complet *'), ' Nadia Saidi ');
  await tester.enterText(_field('Adresse Email *'), 'nadia@example.com');
  await tester.pumpAndSettle();
}

// The people who work in the store, for the partners who may manage them
// (owners, and staff with manage_staff).
void main() {
  late FakeApis apis;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    apis = useFakeApis();
    PackageInfo.setMockInitialValues(
      appName: 'Discount Shop',
      packageName: 'com.example.discount_shop',
      version: '2.4.1',
      buildNumber: '890',
      buildSignature: '',
    );
    useDesignScreen();
  });

  testWidgets('the profile offers the staff to the owner', (tester) async {
    await _openProfile(tester, apis);

    expect(find.text('Employés'), findsOneWidget);
  });

  testWidgets('and not to a cashier', (tester) async {
    apis.profileApi.answers['storeContext'] = storeContextResponse(
      owner: false,
      permissions: ['redeem', 'view_history'],
    );
    await _openProfile(tester, apis);

    expect(find.text('Employés'), findsNothing);
  });

  testWidgets('lists the staff with where each one stands', (tester) async {
    await _openStaff(tester, apis);

    expect(find.text('Karim Haddad'), findsOneWidget);
    expect(find.text('Sara Meziane'), findsOneWidget);
    expect(find.text('Yacine Belkacem'), findsOneWidget);
    expect(find.text('karim@example.com'), findsOneWidget);
    expect(find.text('Actif'), findsOneWidget);
    expect(find.text('Pas encore inscrit'), findsOneWidget);
    expect(find.text('Accès retiré'), findsOneWidget);
    // The numbers are isolated for Arabic.
    expect(find.textContaining('Employés : '), findsOneWidget);
    expect(find.textContaining('Autorisations : '), findsNWidgets(3));
    expect(apis.staffApi.sent('staff'), 1);
  });

  testWidgets('a store without staff says how to add them', (tester) async {
    apis.staffApi.answers['staff'] = staffResponse([]);
    await _openStaff(tester, apis);

    expect(find.text('Aucun employé'), findsOneWidget);
    expect(find.text('AJOUTER UN EMPLOYÉ'), findsOneWidget);
  });

  testWidgets('a list that could not load can be loaded again', (tester) async {
    apis.staffApi.answers['staff'] = noConnection();
    await _openStaff(tester, apis);

    expect(find.text('Impossible de charger les employés'), findsOneWidget);

    apis.staffApi.answers['staff'] = staffResponse();
    await _tap(tester, find.text('Réessayer'));

    expect(find.text('Karim Haddad'), findsOneWidget);
  });

  testWidgets('a new member starts as a cashier in the current branch', (
    tester,
  ) async {
    await _openMember(tester, apis);

    expect(find.text('Ajouter un employé'), findsOneWidget);
    expect(find.textContaining('Nous lui enverrons un email.'), findsOneWidget);
    expect(_ticked(tester, 'Vérifier les cartes'), isTrue);
    expect(_ticked(tester, "Voir l'historique"), isTrue);
    expect(_ticked(tester, 'Produits'), isFalse);
    // The owner can give every permission, this one included.
    expect(find.text('Employés'), findsOneWidget);
    // No remove button for someone not added yet.
    expect(find.text("Retirer l'accès"), findsNothing);
  });

  testWidgets('adds a member, who then comes first in the list', (
    tester,
  ) async {
    await _openMember(tester, apis);
    await _fillNewMember(tester);

    await _tap(tester, find.text('AJOUTER AUX EMPLOYÉS'));

    expect(apis.staffApi.sent('add'), {
      'name': 'Nadia Saidi',
      'email': 'nadia@example.com',
      'permissions': ['redeem', 'view_history'],
      'branch_ids': [1],
    });
    expect(find.text('Employé ajouté'), findsOneWidget);
    expect(find.byType(StaffScreen), findsOneWidget);
    expect(find.text('Nadia Saidi'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Nadia Saidi')).dy,
      lessThan(tester.getTopLeft(find.text('Karim Haddad')).dy),
    );
    expect(find.text('Pas encore inscrit'), findsNWidgets(2));
    await waitForToasts(tester);
  });

  testWidgets('checks the form before sending', (tester) async {
    await _openMember(tester, apis);
    await _tap(tester, find.text('Vérifier les cartes'));
    await _tap(tester, find.text("Voir l'historique"));
    await _tap(tester, find.text('Sidi Bel Abbès - Centre'));

    await _tap(tester, find.text('AJOUTER AUX EMPLOYÉS'));

    // The name and the email.
    expect(find.text('Obligatoire'), findsNWidgets(2));
    expect(find.text('Choisissez au moins une autorisation'), findsOneWidget);
    expect(find.text('Choisissez au moins une agence'), findsOneWidget);
    expect(find.text('Corrigez les champs en rouge'), findsOneWidget);
    expect(apis.staffApi.count('add'), 0);
    await waitForToasts(tester);

    // A choice clears its message.
    await _tap(tester, find.text('Vérifier les cartes'));
    expect(find.text('Choisissez au moins une autorisation'), findsNothing);
  });

  testWidgets("shows the server's errors under their fields", (tester) async {
    apis.staffApi.answers['add'] = validationError({
      'email': "L'adresse email n'est pas valide.",
    });
    await _openMember(tester, apis);
    await _fillNewMember(tester);

    await _tap(tester, find.text('AJOUTER AUX EMPLOYÉS'));

    // Under the field, and in the toast.
    expect(find.text("L'adresse email n'est pas valide."), findsNWidgets(2));
    expect(find.byType(StaffMemberScreen), findsOneWidget);
    await waitForToasts(tester);

    await tester.enterText(_field('Adresse Email *'), 'nadia@example.dz');
    await tester.pump();
    expect(find.text("L'adresse email n'est pas valide."), findsNothing);
  });

  testWidgets('someone already in the staff is said in a toast', (
    tester,
  ) async {
    apis.staffApi.answers['add'] = apiResponse(409, {
      'message': 'Cette personne fait déjà partie des employés.',
    });
    await _openMember(tester, apis);
    await _fillNewMember(tester);

    await _tap(tester, find.text('AJOUTER AUX EMPLOYÉS'));

    expect(
      find.text('Cette personne fait déjà partie des employés.'),
      findsOneWidget,
    );
    expect(find.byType(StaffMemberScreen), findsOneWidget);
    await waitForToasts(tester);
  });

  testWidgets('changes what a member may do', (tester) async {
    await _openMember(tester, apis, 'Karim Haddad');

    expect(find.text('karim@example.com'), findsOneWidget);
    // Name and email are the member's own: not asked.
    expect(find.byType(TextFormField), findsNothing);
    await _tap(tester, find.text('Annuler des promotions'));
    await _tap(tester, find.text('Oran - Akid Lotfi'));

    await _tap(tester, find.text('ENREGISTRER'));

    final (:user, :data) =
        apis.staffApi.sent('update')!
            as ({int user, Map<String, dynamic> data});
    expect(user, 7);
    expect(data, {
      'permissions': ['redeem', 'view_history', 'cancel_redemptions'],
      'branch_ids': [1, 2],
    });
    expect(find.text('Accès enregistré'), findsOneWidget);
    expect(find.byType(StaffScreen), findsOneWidget);
    await waitForToasts(tester);
  });

  testWidgets("removes a member's access after asking", (tester) async {
    await _openMember(tester, apis, 'Karim Haddad');

    await _tap(tester, find.text("Retirer l'accès"));
    expect(find.text("Retirer l'accès ?"), findsOneWidget);
    expect(
      find.textContaining('Karim Haddad ne pourra plus utiliser'),
      findsOneWidget,
    );
    // Not without the confirmation.
    await _tap(tester, find.text('Annuler'));
    expect(apis.staffApi.count('revoke'), 0);

    await _tap(tester, find.text("Retirer l'accès"));
    // The dialog's button.
    await tester.tap(find.text("Retirer l'accès").last);
    await tester.pumpAndSettle();

    expect(apis.staffApi.sent('revoke'), 7);
    expect(find.byType(StaffScreen), findsOneWidget);
    await waitForToasts(tester);
    // Karim's chip, and Yacine's.
    expect(find.text('Accès retiré'), findsNWidgets(2));
    expect(find.text('Actif'), findsNothing);
  });

  testWidgets('gives a removed member their access back', (tester) async {
    await _openMember(tester, apis, 'Yacine Belkacem');

    expect(
      find.textContaining('Cette personne ne peut plus utiliser'),
      findsOneWidget,
    );
    expect(find.text("Retirer l'accès"), findsNothing);

    await _tap(tester, find.text("RÉTABLIR L'ACCÈS"));

    final (:user, data: _) =
        apis.staffApi.sent('update')!
            as ({int user, Map<String, dynamic> data});
    expect(user, 9);
    expect(find.text('Accès rétabli'), findsOneWidget);
    expect(find.byType(StaffScreen), findsOneWidget);
    await waitForToasts(tester);
    expect(find.text('Accès retiré'), findsNothing);
    expect(find.text('Actif'), findsNWidgets(2));
  });

  testWidgets('a manager gives only what they may do themselves', (
    tester,
  ) async {
    apis.profileApi.answers['storeContext'] = storeContextResponse(
      owner: false,
      permissions: ['redeem', 'view_history', 'manage_staff'],
    );
    await _openMember(tester, apis);

    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    expect(find.text('Vérifier les cartes'), findsOneWidget);
    expect(find.text("Voir l'historique"), findsOneWidget);
    expect(find.text('Produits'), findsNothing);
  });

  testWidgets("a manager's own row can't be opened", (tester) async {
    apis.profileApi.answers['storeContext'] = storeContextResponse(
      owner: false,
      permissions: ['redeem', 'view_history', 'manage_staff'],
    );
    apis.staffApi.answers['staff'] = staffResponse([
      staffJson(
        userId: 1,
        name: 'Amina Benali',
        email: 'amina@example.com',
        permissions: ['redeem', 'view_history', 'manage_staff'],
      ),
      ...defaultStaff(),
    ]);
    await _openStaff(tester, apis);

    await _tap(tester, find.text('Amina Benali (vous)'));

    expect(find.byType(StaffMemberScreen), findsNothing);
    expect(find.byType(StaffScreen), findsOneWidget);
  });
}
