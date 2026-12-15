import 'package:discount_shop/core/constant/endpointes.dart';
import 'package:discount_shop/core/constant/enums.dart';
import 'package:discount_shop/features/discounts/logic/discounts_cubit.dart';
import 'package:discount_shop/features/discounts/model/discount_model.dart';
import 'package:discount_shop/features/discounts/screen/add_discount_screen.dart';
import 'package:discount_shop/features/discounts/screen/coupons_screen.dart';
import 'package:discount_shop/features/discounts/screen/manage_discounts_screen.dart';
import 'package:discount_shop/features/login/screen/login_screen.dart';
import 'package:discount_shop/features/navigation/screen/navigation_screen.dart';
import 'package:discount_shop/features/profile/logic/profile_cubit.dart';
import 'package:discount_shop/features/profile/model/branch_model.dart';
import 'package:discount_shop/features/profile/model/profile_repository.dart';
import 'package:discount_shop/features/profile/model/shop_update_model.dart';
import 'package:discount_shop/features/profile/screen/add_branch_screen.dart';
import 'package:discount_shop/features/profile/screen/change_branch_screen.dart';
import 'package:discount_shop/features/profile/screen/profile_screen.dart';
import 'package:discount_shop/features/profile/screen/store_information_screen.dart';
import 'package:discount_shop/features/profile/widget/app_version_text.dart';
import 'package:discount_shop/features/profile/widget/logout_button.dart';
import 'package:discount_shop/logic/user_cubit/user_cubit.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:discount_shop/shared/utils/persist_data.dart';
import 'package:discount_shop/shared/widgets/field_label.dart';
import 'package:discount_shop/shared/widgets/labeled_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_auth_api.dart';
import 'helpers/fake_discounts_api.dart';
import 'helpers/fake_profile_api.dart';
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

/// Types [text] in [field], scrolled into view first.
Future<void> _enter(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// Opens the store information page from the profile tab. Its tile is on the
/// first screen: tapped without scrolling, so the header still shows the
/// store when the page closes.
Future<AppCubits> _openStore(WidgetTester tester, FakeApis apis) async {
  final cubits = await _openProfile(tester, apis);
  await tester.tap(find.text('Informations du magasin'));
  await tester.pumpAndSettle();
  expect(find.byType(StoreInformationScreen), findsOneWidget);
  return cubits;
}

/// The text field under the label [label] (as shown, with " *" if needed).
/// Goes through [FieldLabel]: the setup card shows some of the same words.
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

/// What [field] (a TextFormField) holds.
String _text(WidgetTester tester, Finder field) =>
    tester.widget<TextFormField>(field).controller!.text;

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

  group('ProfileCubit', () {
    test('loads the store from the API, then its branches', () async {
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      final loaded = cubit.state as ProfileLoaded;
      expect(apis.profileApi.sent('shop'), 1);
      expect(loaded.shop.name, 'PC Store - SBA');
      expect(loaded.shop.initials, 'PS');
      expect(loaded.shop.businessCategory?.name, 'Informatique');
      expect(loaded.shop.publicPhone, isNull);
      expect(loaded.shop.setup.missing, ['public_phone', 'active_branch']);
      expect(loaded.access.canEditProfile, isTrue);
      expect(loaded.branches.map((b) => b.name), [
        'Sidi Bel Abbès - Centre',
        'Oran - Akid Lotfi',
        'Tlemcen - Imama',
      ]);
      // The first active branch, until the partner chooses one.
      expect(loaded.branchId, 1);
    });

    test('prefers the store the partner owns', () async {
      apis.profileApi.answers['storeContext'] = apiResponse(200, {
        'data': [
          {
            'id': 1,
            'owner': false,
            'permissions': <String>['redeem'],
          },
          {
            'id': 2,
            'owner': true,
            'permissions': <String>['manage_profile'],
          },
        ],
      });
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      expect(apis.profileApi.sent('shop'), 2);
      expect((cubit.state as ProfileLoaded).access.owner, isTrue);
    });

    test('a partner without a store gets noStore', () async {
      apis.profileApi.answers['storeContext'] = noStoreResponse();
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      expect(cubit.state, const ProfileState.noStore());
      expect(apis.profileApi.count('shop'), 0);
      expect(apis.profileApi.count('branches'), 0);
    });

    test('what needs the store while it loads shares one request', () async {
      final cubit = ProfileCubit(apis.profile);

      // At start: the profile, the products and the discounts.
      final ids = await Future.wait([
        cubit.load().then((_) => 0),
        apis.profile.shopId(),
        apis.profile.shopId(),
      ]);

      expect(ids.skip(1), [1, 1]);
      expect(apis.profileApi.count('storeContext'), 1);
      // Once answered, the store is kept.
      expect(await apis.profile.shopId(), 1);
      expect(apis.profileApi.count('storeContext'), 1);
    });

    test("a log out during the request doesn't share it with the next "
        'account', () async {
      final previous = apis.profile.shopId();
      apis.profile.clear();
      apis.profileApi.answers['storeContext'] = noStoreResponse();

      await expectLater(
        apis.profile.shopId(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.noStore,
          ),
        ),
      );
      expect(apis.profileApi.count('storeContext'), 2);
      // The previous account's call still gets its own answer.
      expect(await previous, 1);
    });

    test('a failed load keeps the reason', () async {
      apis.profileApi.answers['storeContext'] = noConnection();
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      final error = (cubit.state as ProfileError).error as ApiException;
      expect(error.type, ApiErrorType.noConnection);
    });

    test('the chosen branch is kept on this phone', () async {
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      await cubit.selectBranch(2);

      expect((cubit.state as ProfileLoaded).branchId, 2);
      expect(await PersistData.getBranchId(), 2);
      // The next start chooses it again.
      final next = ProfileCubit(ProfileRepository(apis.profileApi));
      await next.load();
      expect((next.state as ProfileLoaded).branchId, 2);
    });

    test('a chosen branch that is no longer active is replaced', () async {
      await PersistData.saveBranchId(3);
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      expect((cubit.state as ProfileLoaded).branchId, 1);
    });

    test('a store without an active branch has no branch', () async {
      apis.profileApi.answers['branches'] = branchesResponse([
        branchJson(active: false),
      ]);
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      expect((cubit.state as ProfileLoaded).branchId, isNull);
    });

    test('updateShop sends the details and keeps what the API saved', () async {
      apis.profileApi.answers['updateShop'] = shopResponse(
        name: 'PC Store - Oran',
        publicPhone: '+213555123456',
        missing: ['active_branch'],
      );
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();
      await cubit.selectBranch(2);

      await cubit.updateShop(
        const ShopUpdateModel(
          name: 'PC Store - Oran',
          businessCategoryId: 1,
          publicPhone: '0555123456',
        ),
      );

      final sent =
          apis.profileApi.sent('updateShop')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.id, 1);
      expect(sent.data, {
        'name': 'PC Store - Oran',
        'description': null,
        'business_category_id': 1,
        'public_phone': '0555123456',
        'public_email': null,
        'website': null,
      });
      final loaded = cubit.state as ProfileLoaded;
      expect(loaded.shop.name, 'PC Store - Oran');
      expect(loaded.shop.publicPhone, '+213555123456');
      expect(loaded.shop.setup.missing, ['active_branch']);
      expect(loaded.branchId, 2);
    });

    test('uploadLogo puts the new logo in the store', () async {
      apis.profileApi.answers['uploadLogo'] = apiResponse(201, {
        'data': {
          'id': 3,
          'url': 'http://localhost:8000/storage/3/logo.jpg',
          'thumbnail_url': 'http://localhost:8000/storage/3/conv/logo.jpg',
        },
      });
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      await cubit.uploadLogo('/photos/logo.jpg');

      expect(apis.profileApi.sent('uploadLogo'), (
        id: 1,
        path: '/photos/logo.jpg',
      ));
      expect((cubit.state as ProfileLoaded).shop.logo?.id, 3);
    });

    test('saveBranch adds a branch, then reloads the store', () async {
      apis.profileApi.answers['branches'] = branchesResponse([]);
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();
      expect((cubit.state as ProfileLoaded).branchId, isNull);
      apis.profileApi.answers
        ..['addBranch'] = dataResponse(branchJson(id: 4), status: 201)
        ..['shop'] = shopResponse(missing: ['public_phone']);

      final branch = await cubit.saveBranch(
        const BranchInputModel(
          name: 'Sidi Bel Abbès - Centre',
          address: "Rue Larbi Ben M'hidi",
          wilaya: 'Sidi Bel Abbès',
          latitude: 35.1899,
          longitude: -0.6309,
        ),
      );

      expect(branch.id, 4);
      expect(apis.profileApi.sent('addBranch'), {
        'name': 'Sidi Bel Abbès - Centre',
        'address': "Rue Larbi Ben M'hidi",
        'wilaya': 'Sidi Bel Abbès',
        'latitude': 35.1899,
        'longitude': -0.6309,
        'active': true,
      });
      final loaded = cubit.state as ProfileLoaded;
      expect(loaded.branches.single.id, 4);
      // The new branch is the one cards are checked in.
      expect(loaded.branchId, 4);
      expect(loaded.shop.setup.missing, ['public_phone']);
    });

    test('saveBranch with a branch id changes that branch', () async {
      apis.profileApi.answers['updateBranch'] = dataResponse(
        branchJson(
          id: 3,
          name: 'Tlemcen - Imama',
          address: 'Cité Imama',
          wilaya: 'Tlemcen',
        ),
      );
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();

      await cubit.saveBranch(
        const BranchInputModel(
          name: 'Tlemcen - Imama',
          address: 'Cité Imama',
          wilaya: 'Tlemcen',
          latitude: 34.8781,
          longitude: -1.3305,
        ),
        branchId: 3,
      );

      final sent =
          apis.profileApi.sent('updateBranch')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.id, 3);
      expect(sent.data['active'], isTrue);
      final loaded = cubit.state as ProfileLoaded;
      expect(loaded.branches, hasLength(3));
      expect(loaded.branches.last.active, isTrue);
      expect(loaded.branchId, 1);
    });

    test('the categories are loaded once', () async {
      final cubit = ProfileCubit(apis.profile);

      expect(await cubit.businessCategories(), hasLength(3));
      expect(await cubit.businessCategories(), hasLength(3));
      expect(apis.profileApi.count('businessCategories'), 1);
    });

    test('reset forgets the store', () async {
      final cubit = ProfileCubit(apis.profile);
      await cubit.load();
      cubit.reset();
      expect(cubit.state, const ProfileState.initial());
    });

    test('a load still on its way when reset is dropped', () async {
      final cubit = ProfileCubit(apis.profile);
      final loading = cubit.load();
      // E.g. the session expired while the store was loading.
      cubit.reset();
      await loading;

      expect(cubit.state, const ProfileState.initial());
      expect(apis.profileApi.count('branches'), 0);
    });
  });

  test('uploaded pictures use the API host, not localhost', () {
    // Tests run as Android, so the API is at 10.0.2.2.
    expect(
      Endpoints.mediaUrl('http://localhost:8000/storage/3/logo.jpg'),
      'http://10.0.2.2:8000/storage/3/logo.jpg',
    );
    expect(
      Endpoints.mediaUrl('https://cdn.example.com/logo.jpg'),
      'https://cdn.example.com/logo.jpg',
    );
  });

  group('DiscountsCubit', () {
    DiscountInputModel input({String title = "Soldes d'hiver"}) =>
        DiscountInputModel(
          title: title,
          conditions: 'Sur tout le magasin',
          type: DiscountType.percentage,
          value: 2000,
          startsAt: DateTime.utc(2026, 12, 20, 8),
          endsAt: DateTime.utc(2027, 1, 20, 22, 59, 59),
          branchIds: const [1, 2],
        );

    test('load gets the store discounts', () async {
      final cubit = DiscountsCubit(apis.discounts);
      await cubit.load();

      final discounts = (cubit.state as DiscountsLoaded).discounts;
      expect(discounts.map((d) => d.title), [
        'Rentrée scolaire',
        'Souris à prix réduit',
        'Black Friday',
      ]);
      expect(discounts.first.type, DiscountType.percentage);
      expect(discounts.first.value, 1500);
      expect(discounts.first.isLive, isTrue);
      expect(discounts[1].productId, 2);
      expect(discounts.last.isApproved, isFalse);
    });

    test('save sends a new discount and puts it first', () async {
      apis.discountsApi.answers['createOffer'] = dataResponse(
        offerJson(
          id: 9,
          title: "Soldes d'hiver",
          value: 2000,
          branchIds: [1, 2],
          status: 'pending',
        ),
        status: 201,
      );
      final cubit = DiscountsCubit(apis.discounts);
      await cubit.load();

      final saved = await cubit.save(input());

      expect(apis.discountsApi.sent('createOffer'), {
        'title': "Soldes d'hiver",
        'conditions': 'Sur tout le magasin',
        'type': 'percentage',
        'value': 2000,
        'coupon_required': false,
        'minimum_minor': 0,
        'cap_minor': null,
        'total_limit': null,
        'member_limit': null,
        'starts_at': '2026-12-20T08:00:00.000Z',
        'ends_at': '2027-01-20T22:59:59.000Z',
        'branch_ids': [1, 2],
      });
      expect(saved.isApproved, isFalse);
      final discounts = (cubit.state as DiscountsLoaded).discounts;
      expect(discounts, hasLength(4));
      expect(discounts.first.id, 9);
    });

    test('save sends the version of the discount it changes', () async {
      apis.discountsApi.answers['updateOffer'] = dataResponse(
        offerJson(title: 'Rentrée 2027', version: 2),
      );
      final cubit = DiscountsCubit(apis.discounts);
      await cubit.load();
      final first = (cubit.state as DiscountsLoaded).discounts.first;

      await cubit.save(input(title: 'Rentrée 2027'), discount: first);

      final sent =
          apis.discountsApi.sent('updateOffer')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.id, 1);
      expect(sent.data['version'], 1);
      expect(sent.data['title'], 'Rentrée 2027');
      final discounts = (cubit.state as DiscountsLoaded).discounts;
      expect(discounts, hasLength(3));
      expect(discounts.first.title, 'Rentrée 2027');
      expect(discounts.first.version, 2);
    });

    test('setPaused pauses a discount', () async {
      apis.discountsApi.answers['setOfferPaused'] = dataResponse(
        offerJson(pausedAt: DateTime.now(), version: 2),
      );
      final cubit = DiscountsCubit(apis.discounts);
      await cubit.load();
      final first = (cubit.state as DiscountsLoaded).discounts.first;

      await cubit.setPaused(first, true);

      expect(apis.discountsApi.sent('setOfferPaused'), (
        id: 1,
        version: 1,
        paused: true,
      ));
      final loaded = cubit.state as DiscountsLoaded;
      expect(loaded.discounts.first.isPaused, isTrue);
      expect(loaded.busy, isEmpty);
    });

    test('a discount changed elsewhere is loaded again', () async {
      apis.discountsApi.answers['setOfferPaused'] = apiResponse(409, {
        'message': 'Cette offre a été modifiée entre-temps.',
      });
      final cubit = DiscountsCubit(apis.discounts);
      await cubit.load();
      final first = (cubit.state as DiscountsLoaded).discounts.first;
      apis.discountsApi.answers['offers'] = offersResponse([
        offerJson(version: 4),
      ]);

      await expectLater(
        cubit.setPaused(first, true),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.conflict,
          ),
        ),
      );
      // The list is loaded again in the background.
      await Future<void>.delayed(Duration.zero);

      final loaded = cubit.state as DiscountsLoaded;
      expect(loaded.discounts.single.version, 4);
      expect(loaded.busy, isEmpty);
    });

    test('a load still on its way when reset is dropped', () async {
      final cubit = DiscountsCubit(apis.discounts);
      final loading = cubit.load();
      cubit.reset();
      await loading;

      expect(cubit.state, const DiscountsState.initial());
    });
  });

  testWidgets('shows the store, the sections and the version', (tester) async {
    await _openProfile(tester, apis);

    expect(find.text('PC Store - SBA'), findsOneWidget);
    expect(find.text('Actif'), findsOneWidget);
    // No public email yet: the category is shown instead.
    expect(find.text('Informatique'), findsOneWidget);
    expect(find.text('COMPTE'), findsOneWidget);
    expect(find.text('Informations du magasin'), findsOneWidget);
    // The branch cards are checked in.
    expect(find.text('Sidi Bel Abbès - Centre'), findsOneWidget);
    expect(find.text('Gérer les promotions'), findsOneWidget);
    expect(find.text('Clair'), findsOneWidget);

    // The version is the last line, under the log out button.
    await tester.scrollUntilVisible(find.byType(AppVersionText), 200);
    await tester.pumpAndSettle();
    expect(find.byType(LogoutButton), findsOneWidget);
    expect(find.textContaining('2.4.1'), findsOneWidget);
    expect(find.textContaining('890'), findsOneWidget);
  });

  testWidgets('a partner without a store is told so', (tester) async {
    apis.profileApi.answers['storeContext'] = noStoreResponse();
    await _openProfile(tester, apis);

    expect(find.text('Pas encore de magasin'), findsOneWidget);
    // The store pages need a store.
    await tester.tap(find.text('Informations du magasin'));
    await tester.pumpAndSettle();
    expect(find.byType(StoreInformationScreen), findsNothing);
  });

  testWidgets('a failed load says why and offers a retry', (tester) async {
    apis.profileApi.answers['storeContext'] = noConnection();
    await _openProfile(tester, apis);

    expect(find.text("Votre magasin n'a pas pu être chargé"), findsOneWidget);
    expect(
      find.text(
        'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
      ),
      findsOneWidget,
    );

    apis.profileApi.answers['storeContext'] = storeContextResponse();
    await tester.tap(find.text('Réessayer').first);
    await tester.pumpAndSettle();
    expect(find.text('PC Store - SBA'), findsOneWidget);
  });

  testWidgets('the language switch changes the language', (tester) async {
    final cubits = await _openProfile(tester, apis);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(cubits.lang.state.locale, const Locale('en'));
    expect(find.text('Store Information'), findsOneWidget);
    expect(find.text('ACCOUNT'), findsOneWidget);
  });

  group('store information', () {
    Future<void> save(WidgetTester tester) =>
        _tap(tester, find.text('ENREGISTRER'));

    testWidgets('shows the API details and what the store still needs', (
      tester,
    ) async {
      await _openStore(tester, apis);

      expect(find.text('Pas encore visible'), findsOneWidget);
      expect(
        find.text('Terminez la configuration de votre magasin'),
        findsOneWidget,
      );
      expect(find.textContaining('2/4'), findsOneWidget);
      expect(find.text('Informatique'), findsOneWidget);
      expect(_text(tester, _field('Nom du magasin *')), 'PC Store - SBA');
      // The Save button only appears once something changed.
      expect(find.text('ENREGISTRER'), findsNothing);
    });

    testWidgets('saves the details and goes back to the profile', (
      tester,
    ) async {
      apis.profileApi.answers['updateShop'] = shopResponse(
        name: 'PC Store - Oran',
        publicPhone: '+213555123456',
        website: 'https://pcstore.dz',
        missing: ['active_branch'],
      );
      await _openStore(tester, apis);

      await tester.enterText(_field('Nom du magasin *'), 'PC Store - Oran');
      await tester.enterText(_field('Téléphone public'), '0555 12 34 56');
      await tester.enterText(_field('Site web'), 'pcstore.dz');
      await tester.pumpAndSettle();
      await save(tester);

      final sent =
          apis.profileApi.sent('updateShop')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.data['name'], 'PC Store - Oran');
      expect(sent.data['public_phone'], '0555123456');
      expect(sent.data['website'], 'https://pcstore.dz');
      expect(sent.data['business_category_id'], 1);
      expect(find.byType(StoreInformationScreen), findsNothing);
      expect(find.text('Informations enregistrées'), findsOneWidget);
      expect(find.text('PC Store - Oran'), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('checks the fields before sending', (tester) async {
      await _openStore(tester, apis);

      await tester.enterText(_field('Nom du magasin *'), ' ');
      await tester.enterText(_field('Téléphone public'), '12345');
      await tester.enterText(_field('E-mail public'), 'pcstore@');
      await tester.pumpAndSettle();
      await save(tester);

      expect(find.text('Obligatoire'), findsOneWidget);
      expect(
        find.text('Entrez un numéro algérien, ex. 0555123456'),
        findsOneWidget,
      );
      expect(find.text('Entrez une adresse e-mail valide'), findsOneWidget);
      expect(apis.profileApi.count('updateShop'), 0);
      await waitForToasts(tester);
    });

    testWidgets('server errors go under their field and in a toast', (
      tester,
    ) async {
      apis.profileApi.answers['updateShop'] = validationError({
        'public_email': 'Cette adresse est refusée.',
      });
      await _openStore(tester, apis);

      await tester.enterText(_field('E-mail public'), 'contact@pcstore.dz');
      await tester.pumpAndSettle();
      await save(tester);

      expect(find.text('Cette adresse est refusée.'), findsNWidgets(2));
      expect(find.byType(StoreInformationScreen), findsOneWidget);
      await waitForToasts(tester);

      // Editing the field hides its error.
      await tester.enterText(_field('E-mail public'), 'hello@pcstore.dz');
      await tester.pumpAndSettle();
      expect(find.text('Cette adresse est refusée.'), findsNothing);
    });

    testWidgets('the category list changes the category', (tester) async {
      apis.profileApi.answers['updateShop'] = shopResponse(
        category: {'id': 2, 'name': 'Restauration'},
      );
      await _openStore(tester, apis);

      // The field is below the setup card.
      await _tap(tester, find.text('Informatique'));
      expect(find.text('Mode'), findsOneWidget);
      await tester.tap(find.text('Restauration'));
      await tester.pumpAndSettle();

      expect(find.text('Restauration'), findsOneWidget);
      await save(tester);
      final sent =
          apis.profileApi.sent('updateShop')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.data['business_category_id'], 2);
      await waitForToasts(tester);
    });

    testWidgets('a missing step opens its field', (tester) async {
      await _openStore(tester, apis);

      // "Téléphone public" is both a step of the card and a field label.
      await tester.tap(find.text('Téléphone public').first);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('0555123456');
      await tester.pumpAndSettle();

      expect(_text(tester, _field('Téléphone public')), '0555123456');
    });

    testWidgets('without the permission, everything is read only', (
      tester,
    ) async {
      apis.profileApi.answers['storeContext'] = storeContextResponse(
        owner: false,
        permissions: ['redeem'],
      );
      await _openStore(tester, apis);

      expect(
        find.text(
          'Seul le propriétaire ou un gérant du magasin peut modifier ces '
          'informations.',
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.photo_camera_outlined), findsNothing);
      final name = tester.widget<TextField>(
        find.descendant(
          of: _field('Nom du magasin *'),
          matching: find.byType(TextField),
        ),
      );
      expect(name.enabled, isFalse);
    });

    testWidgets('a new logo is sent at once', (tester) async {
      const picker = MethodChannel('plugins.flutter.io/image_picker');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        picker,
        (call) async => '/photos/logo.jpg',
      );
      addTearDown(() => messenger.setMockMethodCallHandler(picker, null));
      apis.profileApi.answers['uploadLogo'] = apiResponse(201, {
        'data': {
          'id': 3,
          'url': 'http://localhost:8000/storage/3/logo.jpg',
          'thumbnail_url': 'http://localhost:8000/storage/3/conv/logo.jpg',
        },
      });
      final cubits = await _openStore(tester, apis);

      await tester.tap(find.byIcon(Icons.photo_camera_outlined));
      await tester.pumpAndSettle();

      expect(apis.profileApi.sent('uploadLogo'), (
        id: 1,
        path: '/photos/logo.jpg',
      ));
      expect((cubits.profile.state as ProfileLoaded).shop.logo?.id, 3);
      expect(find.text('Logo mis à jour'), findsOneWidget);
      await waitForToasts(tester);
      // The profile tab, hidden under this page, tries to load the new logo;
      // tests answer every HTTP call with 400, so that load fails.
      tester.takeException();
    });
  });

  group('branches', () {
    Future<void> save(WidgetTester tester) =>
        _tap(tester, find.text("ENREGISTRER L'AGENCE"));

    testWidgets('change branch selects the tapped branch', (tester) async {
      final cubits = await _openProfile(tester, apis);

      await _tap(tester, find.text("Changer d'agence"));
      expect(find.byType(ChangeBranchScreen), findsOneWidget);
      expect(
        find.text('Inactive : les cartes ne peuvent pas y être vérifiées'),
        findsOneWidget,
      );

      // An inactive branch can't be chosen.
      await tester.tap(find.text('Tlemcen - Imama'));
      await tester.pumpAndSettle();
      expect((cubits.profile.state as ProfileLoaded).branchId, 1);

      await tester.tap(find.text('Oran - Akid Lotfi'));
      await tester.pumpAndSettle();

      expect((cubits.profile.state as ProfileLoaded).branchId, 2);
      expect(await PersistData.getBranchId(), 2);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Agence changée'), findsOneWidget);
      expect(find.text('Oran - Akid Lotfi'), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('a new branch starts from what the application said', (
      tester,
    ) async {
      apis.profileApi.answers['addBranch'] = dataResponse(
        branchJson(
          id: 4,
          name: 'PC Store - SBA',
          address: "Rue Larbi Ben M'hidi, Sidi Bel Abbes",
          latitude: '35.1899000',
          longitude: '-0.6308000',
        ),
        status: 201,
      );
      final cubits = await _openProfile(tester, apis);
      await _tap(tester, find.text("Changer d'agence"));
      await _tap(tester, find.text('Ajouter une agence'));
      expect(find.byType(AddBranchScreen), findsOneWidget);

      final fields = find.byType(TextFormField);
      expect(_text(tester, fields.at(0)), 'PC Store - SBA');
      expect(
        _text(tester, fields.at(1)),
        "Rue Larbi Ben M'hidi, Sidi Bel Abbes",
      );

      // The wilaya and the position are missing.
      await save(tester);
      expect(find.text('Obligatoire'), findsNWidgets(2));
      expect(apis.profileApi.count('addBranch'), 0);

      await _enter(tester, fields.at(2), 'Sidi Bel Abbès');
      await _enter(tester, fields.at(3), '35.1899, -0.6308');
      await save(tester);

      expect(apis.profileApi.sent('addBranch'), {
        'name': 'PC Store - SBA',
        'address': "Rue Larbi Ben M'hidi, Sidi Bel Abbes",
        'wilaya': 'Sidi Bel Abbès',
        'latitude': 35.1899,
        'longitude': -0.6308,
        'active': true,
      });
      expect(find.byType(ChangeBranchScreen), findsOneWidget);
      expect((cubits.profile.state as ProfileLoaded).branches, hasLength(4));
      expect(find.text('Agence enregistrée'), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('a branch is edited and turned on', (tester) async {
      apis.profileApi.answers['updateBranch'] = dataResponse(
        branchJson(
          id: 3,
          name: 'Tlemcen - Imama',
          address: 'Cité Imama',
          wilaya: 'Tlemcen',
          latitude: '34.8781000',
          longitude: '-1.3305000',
        ),
      );
      final cubits = await _openProfile(tester, apis);
      await _tap(tester, find.text("Changer d'agence"));

      await _tap(tester, find.byIcon(Icons.edit_outlined).at(2));
      expect(find.text("Modifier l'agence"), findsOneWidget);
      final fields = find.byType(TextFormField);
      expect(_text(tester, fields.at(0)), 'Tlemcen - Imama');
      expect(_text(tester, fields.at(3)), '34.8781, -1.3305');

      await _tap(tester, find.byType(Switch));
      await save(tester);

      final sent =
          apis.profileApi.sent('updateBranch')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.id, 3);
      expect(sent.data, {
        'name': 'Tlemcen - Imama',
        'address': 'Cité Imama',
        'wilaya': 'Tlemcen',
        'latitude': 34.8781,
        'longitude': -1.3305,
        'active': true,
      });
      final branches = (cubits.profile.state as ProfileLoaded).branches;
      expect(branches.last.active, isTrue);
      expect(find.byType(ChangeBranchScreen), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('staff can only choose their branch', (tester) async {
      apis.profileApi.answers['storeContext'] = storeContextResponse(
        owner: false,
        permissions: ['redeem', 'view_history'],
      );
      await _openProfile(tester, apis);
      await _tap(tester, find.text("Changer d'agence"));

      expect(find.text('Oran - Akid Lotfi'), findsOneWidget);
      expect(find.text('Ajouter une agence'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
    });
  });

  group('discounts', () {
    Future<void> save(WidgetTester tester) =>
        _tap(tester, find.text('ENREGISTRER LA PROMOTION'));

    testWidgets('manage discounts shows them and pauses one', (tester) async {
      apis.discountsApi.answers['setOfferPaused'] = dataResponse(
        offerJson(pausedAt: DateTime.now(), version: 2),
      );
      final cubits = await _openProfile(tester, apis);

      await _tap(tester, find.text('Gérer les promotions'));
      expect(find.byType(ManageDiscountsScreen), findsOneWidget);
      expect(find.text('Rentrée scolaire'), findsOneWidget);
      expect(find.text('Souris à prix réduit'), findsOneWidget);
      expect(find.text('Black Friday'), findsOneWidget);
      expect(find.text('En attente de validation'), findsOneWidget);
      // The administrator's coin cost, or when it will come.
      expect(find.textContaining('Coût en pièces : '), findsNWidgets(2));
      expect(find.text('Coût en pièces fixé à la validation'), findsOneWidget);

      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      expect(apis.discountsApi.sent('setOfferPaused'), (
        id: 1,
        version: 1,
        paused: true,
      ));
      final discounts = (cubits.discounts.state as DiscountsLoaded).discounts;
      expect(discounts.first.isPaused, isTrue);
      expect(find.text('Promotion mise en pause'), findsOneWidget);
      expect(find.text('En pause'), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('a discount opens for editing and is sent with its version', (
      tester,
    ) async {
      apis.discountsApi.answers['updateOffer'] = dataResponse(
        offerJson(title: 'Rentrée 2027', version: 2),
      );
      await _openProfile(tester, apis);
      await _tap(tester, find.text('Gérer les promotions'));

      await _tap(tester, find.text('Rentrée scolaire'));
      expect(find.byType(AddDiscountScreen), findsOneWidget);
      expect(find.text('Modifier la promotion'), findsOneWidget);
      expect(_text(tester, _field('Pourcentage *')), '15');
      expect(_text(tester, _field('Titre *')), 'Rentrée scolaire');

      await _enter(tester, _field('Titre *'), 'Rentrée 2027');
      await save(tester);

      final sent =
          apis.discountsApi.sent('updateOffer')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.id, 1);
      expect(sent.data['title'], 'Rentrée 2027');
      expect(sent.data['value'], 1500);
      expect(sent.data['version'], 1);
      expect(sent.data['branch_ids'], [1]);
      expect(find.byType(ManageDiscountsScreen), findsOneWidget);
      expect(find.text('Rentrée 2027'), findsOneWidget);
      expect(find.text('Promotion enregistrée'), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('changing what an approved discount gives asks first', (
      tester,
    ) async {
      apis.discountsApi.answers['updateOffer'] = dataResponse(
        offerJson(value: 2000, status: 'pending', version: 2),
      );
      await _openProfile(tester, apis);
      await _tap(tester, find.text('Gérer les promotions'));
      await _tap(tester, find.text('Rentrée scolaire'));

      await _enter(tester, _field('Pourcentage *'), '20');
      await save(tester);
      expect(find.text('La renvoyer en vérification ?'), findsOneWidget);

      // Cancelling sends nothing.
      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle();
      expect(apis.discountsApi.count('updateOffer'), 0);

      await save(tester);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      final sent =
          apis.discountsApi.sent('updateOffer')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.data['value'], 2000);
      expect(
        find.text('Promotion envoyée : notre équipe va bientôt la vérifier'),
        findsOneWidget,
      );
      await waitForToasts(tester);
    });

    test('only changes to what members get need a new review', () {
      final old = DiscountModel.fromJson(offerJson());
      DiscountInputModel input({
        String title = 'Rentrée scolaire',
        int value = 1500,
        bool coupon = false,
      }) => DiscountInputModel(
        title: title,
        conditions: old.conditions,
        type: old.type,
        value: value,
        couponRequired: coupon,
        startsAt: old.startsAt,
        endsAt: old.endsAt.add(const Duration(days: 7)),
        branchIds: const [1, 2],
      );

      expect(input(title: 'Autre titre').changesBenefitOf(old), isFalse);
      expect(input(value: 2000).changesBenefitOf(old), isTrue);
      expect(input(coupon: true).changesBenefitOf(old), isTrue);
    });

    testWidgets('add discount checks the fields, then sends it', (
      tester,
    ) async {
      apis.discountsApi.answers['createOffer'] = dataResponse(
        offerJson(
          id: 9,
          title: "Soldes d'hiver",
          value: 2000,
          branchIds: [1, 2],
          status: 'pending',
        ),
        status: 201,
      );
      await _openProfile(tester, apis);
      await _tap(tester, find.text('Ajouter des promotions'));
      expect(find.byType(AddDiscountScreen), findsOneWidget);
      expect(
        find.text(
          'Notre équipe vérifie les nouvelles promotions avant que les '
          'membres puissent en profiter.',
        ),
        findsOneWidget,
      );

      await save(tester);
      // The percentage, the title and the conditions.
      expect(find.text('Obligatoire'), findsNWidgets(3));
      expect(apis.discountsApi.count('createOffer'), 0);
      await waitForToasts(tester);

      await _tap(tester, find.textContaining('-20%'));
      expect(_text(tester, _field('Pourcentage *')), '20');
      await _enter(tester, _field('Titre *'), "Soldes d'hiver");
      await _enter(tester, _field('Conditions *'), 'Sur tout le magasin');
      await save(tester);

      final sent =
          apis.discountsApi.sent('createOffer')! as Map<String, dynamic>;
      expect(sent['title'], "Soldes d'hiver");
      expect(sent['conditions'], 'Sur tout le magasin');
      expect(sent['type'], 'percentage');
      expect(sent['value'], 2000);
      // Every active branch, unless the partner chooses.
      expect(sent['branch_ids'], [1, 2]);
      expect(sent['coupon_required'], isFalse);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(
        find.text('Promotion envoyée : notre équipe va bientôt la vérifier'),
        findsOneWidget,
      );
      await waitForToasts(tester);
    });

    testWidgets('coupon codes are made for a discount that needs them', (
      tester,
    ) async {
      apis.discountsApi.answers
        ..['offers'] = offersResponse([offerJson(couponRequired: true)])
        ..['createCoupons'] = dataResponse({
          'coupons': [
            couponJson(id: 1, code: 'CP-7K2M9QXA'),
            couponJson(id: 2, code: 'CP-3H8T1ZPE'),
          ],
        }, status: 201);
      await _openProfile(tester, apis);
      await _tap(tester, find.text('Gérer les promotions'));

      await _tap(tester, find.text('Codes promo'));
      expect(find.byType(CouponsScreen), findsOneWidget);
      expect(find.text("Aucun code pour l'instant"), findsOneWidget);

      await _tap(tester, find.text('CRÉER DES CODES'));
      expect(find.text('Nouveaux codes promo'), findsOneWidget);
      await _tap(tester, find.text('CRÉER DES CODES').last);

      final sent =
          apis.discountsApi.sent('createCoupons')!
              as ({
                int offer,
                String idempotencyKey,
                int quantity,
                int maxUses,
                String? code,
              });
      expect(sent.offer, 1);
      expect(sent.quantity, 10);
      expect(sent.maxUses, 1);
      expect(sent.code, isNull);
      expect(sent.idempotencyKey, isNotEmpty);
      expect(find.textContaining('CP-7K2M9QXA'), findsOneWidget);
      expect(find.textContaining('CP-3H8T1ZPE'), findsOneWidget);
      expect(find.textContaining('Codes créés'), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('staff who cannot manage offers only see them', (tester) async {
      apis.profileApi.answers['storeContext'] = storeContextResponse(
        owner: false,
        permissions: ['redeem', 'view_history'],
      );
      await _openProfile(tester, apis);

      // "Add discounts" is off.
      await _tap(tester, find.text('Ajouter des promotions'));
      expect(find.byType(AddDiscountScreen), findsNothing);

      await _tap(tester, find.text('Gérer les promotions'));
      expect(find.text('Rentrée scolaire'), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
      expect(find.text('Codes promo'), findsNothing);
      expect(find.text('AJOUTER UNE PROMOTION'), findsNothing);
    });
  });

  testWidgets('log out asks first, forgets the session, opens the login', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({
      'x-auth-token': '9|tok',
      'remember-me': 'true',
      'locale': 'fr',
    });
    final cubits = AppCubits(apis);
    cubits.navigation.selectTab(NavTab.profile);
    // NavigationScreen is the one that leaves for the login.
    await tester.pumpWidget(storeApp(cubits, home: const NavigationScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.byType(LogoutButton), 200);
    await tester.tap(find.byType(LogoutButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Déconnexion'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(cubits.user.state, const UserState.initial());
    expect(cubits.profile.state, const ProfileState.initial());
    expect(cubits.discounts.state, const DiscountsState.initial());
    expect(cubits.navigation.state.tab, NavTab.home);
    expect(await PersistData.getAccessToken(), isNull);
    expect(await PersistData.readData('locale'), 'fr');
    expect(apis.auth.sent('logout'), '9|tok');
  });

  testWidgets('shows the signed-in account from auth/me', (tester) async {
    await _openProfile(tester, apis);

    expect(find.text('Amina Benali'), findsOneWidget);
    expect(find.text('AB'), findsOneWidget);
    expect(find.textContaining('amina@example.com'), findsOneWidget);
    expect(find.textContaining('+213555123456'), findsOneWidget);
  });

  testWidgets('a failed account load offers a retry', (tester) async {
    apis.auth.answers['me'] = noConnection();
    await _openProfile(tester, apis);

    expect(find.text("Votre compte n'a pas pu être chargé"), findsOneWidget);

    apis.auth.answers['me'] = meResponse();
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Amina Benali'), findsOneWidget);
    expect(find.text("Votre compte n'a pas pu être chargé"), findsNothing);
  });
}
