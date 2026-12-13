import 'package:discount_shop/core/constant/enums.dart';
import 'package:discount_shop/features/history/logic/history_cubit.dart';
import 'package:discount_shop/features/home/logic/home_cubit.dart';
import 'package:discount_shop/features/home/screen/home_screen.dart';
import 'package:discount_shop/features/login/screen/login_screen.dart';
import 'package:discount_shop/features/navigation/logic/navigation_cubit.dart';
import 'package:discount_shop/features/navigation/screen/navigation_screen.dart';
import 'package:discount_shop/features/navigation/widget/nav_bar_item.dart';
import 'package:discount_shop/features/profile/logic/profile_cubit.dart';
import 'package:discount_shop/features/profile/screen/store_information_screen.dart';
import 'package:discount_shop/shared/widgets/field_label.dart';
import 'package:discount_shop/shared/widgets/labeled_text_field.dart';
import 'package:discount_shop/shared/widgets/select_chip.dart';
import 'package:discount_shop/logic/user_cubit/user_cubit.dart';
import 'package:discount_shop/shared/utils/persist_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/fake_products_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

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
    cubits = AppCubits(apis);
    useDesignScreen();
  });

  Future<void> open(WidgetTester tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(storeApp(cubits, home: const NavigationScreen()));
    await tester.pumpAndSettle();
  }

  group('NavigationCubit', () {
    test('starts on the home tab', () {
      expect(NavigationCubit().state.tab, NavTab.home);
    });

    test('selectTab emits the new tab', () {
      final cubit = NavigationCubit()..selectTab(NavTab.profile);
      expect(cubit.state.tab, NavTab.profile);
    });
  });

  testWidgets('opens on the home tab with the store products', (tester) async {
    await open(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Mes promotions'), findsOneWidget);
    expect(find.text('Clavier mécanique RGB'), findsOneWidget);
    expect(find.text('Ajouter un produit'), findsOneWidget);

    final items = tester.widgetList<NavBarItem>(find.byType(NavBarItem));
    expect(items.map((i) => i.selected), [true, false, false, false]);
  });

  testWidgets('loads the account and the store at start', (tester) async {
    await open(tester);

    expect(apis.auth.calls.where((call) => call.method == 'me'), hasLength(1));
    expect((cubits.user.state as UserLoaded).user.email, 'amina@example.com');
    final profile = cubits.profile.state as ProfileLoaded;
    expect(profile.shop.name, 'PC Store - SBA');
    expect(profile.branchId, 1);
  });

  testWidgets('an expired session goes back to the login and forgets the '
      'store data', (tester) async {
    apis.auth.answers['me'] = unauthenticated();
    cubits.navigation.selectTab(NavTab.history);
    await open(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(NavigationScreen), findsNothing);
    expect(
      find.text('Votre session a expiré. Reconnectez-vous.'),
      findsOneWidget,
    );
    expect(cubits.navigation.state.tab, NavTab.home);
    expect(cubits.profile.state, const ProfileState.initial());
    expect(cubits.home.state, const HomeState.initial());
    expect(cubits.history.state, const HistoryState.initial());
    expect(await PersistData.getAccessToken(), isNull);
    await waitForToasts(tester);
  });

  testWidgets('no connection keeps the partner in the app', (tester) async {
    apis.auth.answers['me'] = noConnection();
    await open(tester);

    expect(find.byType(NavigationScreen), findsOneWidget);
    expect(await PersistData.getAccessToken(), '5|tok');
  });

  testWidgets('a category chip asks for that category', (tester) async {
    await open(tester);
    apis.productsApi.answers['products'] = productsResponse([
      productJson(
        id: 3,
        name: 'Sac à dos 25 L',
        priceMinor: 480000,
        categoryId: 2,
        status: 'pending',
      ),
    ]);

    await tester.tap(find.widgetWithText(SelectChip, 'Accessoires'));
    await tester.pumpAndSettle();

    expect(find.text('Sac à dos 25 L'), findsOneWidget);
    expect(find.text('Clavier mécanique RGB'), findsNothing);
    expect((cubits.home.state as HomeLoaded).categoryId, 2);
  });

  testWidgets('tapping a nav bar icon switches the tab', (tester) async {
    await open(tester);

    await tester.tap(find.byType(NavBarItem).at(1));
    await tester.pumpAndSettle();

    expect(cubits.navigation.state.tab, NavTab.history);
    expect(find.text('Historique des transactions'), findsOneWidget);
    expect(find.text('Rentrée scolaire'), findsOneWidget);
    expect(find.text('Mes promotions'), findsNothing);

    await tester.tap(find.byType(NavBarItem).first);
    await tester.pumpAndSettle();
    expect(find.text('Mes promotions'), findsOneWidget);
  });

  testWidgets('the add button opens the camera or gallery choice', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.text('Ajouter un produit'));
    await tester.pumpAndSettle();

    expect(find.text('Prendre une photo'), findsOneWidget);
    expect(find.text('Importer depuis la galerie'), findsOneWidget);
  });

  testWidgets('without the permission, products cannot be added', (
    tester,
  ) async {
    apis.profileApi.answers['storeContext'] = storeContextResponse(
      owner: false,
      permissions: ['redeem', 'view_history'],
    );
    await open(tester);

    expect(find.text('Clavier mécanique RGB'), findsOneWidget);
    expect(find.text('Ajouter un produit'), findsNothing);
  });

  // Android can draw the first frame before the screen has a size, which
  // makes every ScreenUtil value 0. The painters must survive that.
  testWidgets('survives a first frame with a zero-size screen', (tester) async {
    tester.view.physicalSize = Size.zero;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(storeApp(cubits, home: const NavigationScreen()));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  // A store just approved has no public phone or branch yet: members can't
  // see it, nor its products and discounts, and the partner must be told.
  group('store setup on the home tab', () {
    const title = 'Terminez la configuration de votre magasin';

    /// The phone field of the store information page.
    Finder phoneField() => find.descendant(
      of: find.ancestor(
        of: find.descendant(
          of: find.byType(FieldLabel),
          matching: find.text('Téléphone public'),
        ),
        matching: find.byType(LabeledTextField),
      ),
      matching: find.byType(TextFormField),
    );

    testWidgets('until members can see the store, the home says what it '
        'misses', (tester) async {
      await open(tester);

      expect(find.text(title), findsOneWidget);
      expect(
        find.text(
          'Les membres ne verront vos produits et vos promotions '
          "qu'une fois ces étapes terminées.",
        ),
        findsOneWidget,
      );
      expect(find.textContaining('2/4'), findsOneWidget);
      expect(find.text('Téléphone public'), findsOneWidget);
      expect(find.text('Une agence active'), findsOneWidget);
      // Only what is left: the name is there already.
      expect(find.text('Nom du magasin'), findsNothing);
    });

    testWidgets('a missing step opens the store information at that step', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.text('Téléphone public'));
      await tester.pumpAndSettle();
      expect(find.byType(StoreInformationScreen), findsOneWidget);

      // The phone field has the focus: what is typed goes in it.
      tester.testTextInput.enterText('0555123456');
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(phoneField()).controller!.text,
        '0555123456',
      );
    });

    testWidgets('saving the missing phone takes the card off the home', (
      tester,
    ) async {
      apis.profileApi.answers['updateShop'] = shopResponse(
        publicPhone: '+213555123456',
        missing: [],
      );
      await open(tester);
      await tester.tap(find.text('Téléphone public'));
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('0555123456');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('ENREGISTRER'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ENREGISTRER'));
      await tester.pumpAndSettle();

      expect(find.byType(StoreInformationScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(title), findsNothing);
      await waitForToasts(tester);
    });

    testWidgets('once members can see the store, the home shows no setup', (
      tester,
    ) async {
      apis.profileApi.answers['shop'] = shopResponse(
        publicPhone: '+213555123456',
        missing: [],
      );
      await open(tester);

      expect(find.text(title), findsNothing);
      expect(find.text('Clavier mécanique RGB'), findsOneWidget);
    });

    testWidgets('without the permission, its steps open nothing', (
      tester,
    ) async {
      apis.profileApi.answers['storeContext'] = storeContextResponse(
        owner: false,
        permissions: ['redeem', 'view_history'],
      );
      await open(tester);

      expect(find.text(title), findsOneWidget);
      await tester.tap(find.text('Téléphone public'));
      await tester.pumpAndSettle();
      expect(find.byType(StoreInformationScreen), findsNothing);
    });
  });
}
