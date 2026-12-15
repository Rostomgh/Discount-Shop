import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/discounts/model/discount_model.dart';
import 'package:discount_shop/features/history/model/redemption_model.dart';
import 'package:discount_shop/features/member_validation/logic/member_validation_cubit.dart';
import 'package:discount_shop/features/member_validation/model/redemption_input_model.dart';
import 'package:discount_shop/features/member_validation/screen/member_validation_screen.dart';
import 'package:discount_shop/features/member_validation/widget/redemption_form.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_auth_api.dart';
import 'helpers/fake_discounts_api.dart';
import 'helpers/fake_history_api.dart';
import 'helpers/fake_member_validation_api.dart';
import 'helpers/fake_products_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

/// What member validation returned to the page that opened it.
RedemptionModel? _result;

/// A page with a button that opens member validation for [cardCode], as the
/// scanner does.
class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TextButton(
        onPressed: () async {
          _result = await Navigator.pushNamed<RedemptionModel>(
            context,
            Routes.memberValidation,
            arguments: (code: cardCode, scanned: true),
          );
        },
        child: const Text('open'),
      ),
    );
  }
}

DiscountModel _offer(Map<String, dynamic> json) => DiscountModel.fromJson(json);

void main() {
  late FakeApis apis;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    _result = null;
    FlutterSecureStorage.setMockInitialValues({});
    apis = useFakeApis();
    useDesignScreen();
  });

  group('MemberValidationCubit', () {
    late MemberValidationCubit cubit;

    setUp(() => cubit = MemberValidationCubit(apis.member, code: cardCode));

    test('checks the card in the branch, then lists its discounts', () async {
      await cubit.load();

      expect(apis.memberApi.sent('verifyCard'), (
        branchId: 1,
        cardCode: cardCode,
      ));
      final loaded = cubit.state as MemberValidationLoaded;
      expect(loaded.member.name, 'Soundous Bel');
      expect(loaded.member.initials, 'SB');
      expect(loaded.member.state, 'active');
      // "Black Friday" waits for review.
      expect(loaded.offers.map((o) => o.id), [1, 2]);
      expect(loaded.selectedId, isNull);
    });

    test('the branch chosen on this phone is used', () async {
      await apis.profile.selectBranch(2);
      await cubit.load();

      expect(
        (apis.memberApi.sent('verifyCard')!
                as ({int branchId, String cardCode}))
            .branchId,
        2,
      );
      // Both live discounts are for branch 1 only.
      expect((cubit.state as MemberValidationLoaded).offers, isEmpty);
    });

    test('a single discount is picked, with its product', () async {
      apis.discountsApi.answers['offers'] = offersResponse([
        offerJson(
          id: 2,
          title: 'Souris à prix réduit',
          type: 'special_price',
          value: 290000,
          productId: 2,
        ),
      ]);
      apis.productsApi.answers['product'] = dataResponse(
        productJson(id: 2, name: 'Souris sans fil', priceMinor: 350000),
      );

      await cubit.load();

      final loaded = cubit.state as MemberValidationLoaded;
      expect(loaded.selectedId, 2);
      expect(loaded.products[2]?.priceMinor, 350000);
    });

    test("the API's refusal is the error", () async {
      apis.memberApi.answers['verifyCard'] = expiredCodeResponse();
      await cubit.load();

      final error =
          (cubit.state as MemberValidationError).error as ApiException;
      expect(error.type, ApiErrorType.validation);
      expect(error.serverMessage, 'Code de carte invalide ou expiré.');
    });

    test('without an active branch, no card is checked', () async {
      apis.profileApi.answers['branches'] = branchesResponse([
        branchJson(active: false),
      ]);
      await cubit.load();

      final error =
          (cubit.state as MemberValidationError).error as ApiException;
      expect(error.type, ApiErrorType.noBranch);
      expect(apis.memberApi.count('verifyCard'), 0);
    });

    test('redeem sends the purchase, and a retry uses the same key', () async {
      await cubit.load();
      final offer = (cubit.state as MemberValidationLoaded).offers.first;
      const purchase = RedemptionInputModel(purchaseMinor: 250000);
      apis.memberApi.answers['redeem'] = noConnection();

      await expectLater(
        cubit.redeem(offer, purchase),
        throwsA(isA<ApiException>()),
      );
      final first = apis.memberApi.sent('redeem')! as Map<String, dynamic>;
      expect(first, {
        'idempotency_key': first['idempotency_key'],
        'branch_id': 1,
        'card_code': cardCode,
        'offer_id': 1,
        'expected_coin_cost': 50,
        'purchase_minor': 250000,
      });
      expect(first['idempotency_key'], matches(RegExp(r'^[0-9a-f-]{36}$')));

      apis.memberApi.answers['redeem'] = dataResponse(
        redemptionJson(),
        status: 201,
      );
      final redemption = await cubit.redeem(offer, purchase);
      final retry = apis.memberApi.sent('redeem')! as Map<String, dynamic>;
      expect(retry['idempotency_key'], first['idempotency_key']);
      expect(redemption.discountMinor, 37500);
      expect((cubit.state as MemberValidationLoaded).redeeming, isFalse);

      // Another purchase is another redemption.
      await cubit.redeem(
        offer,
        const RedemptionInputModel(purchaseMinor: 300000),
      );
      final other = apis.memberApi.sent('redeem')! as Map<String, dynamic>;
      expect(other['idempotency_key'], isNot(first['idempotency_key']));
    });

    test('a product discount sends the products bought', () async {
      await cubit.load();
      final offer = (cubit.state as MemberValidationLoaded).offers.last;

      await cubit.redeem(
        offer,
        const RedemptionInputModel(items: {2: 2}, couponCode: 'RENTREE-2026'),
      );

      final sent = apis.memberApi.sent('redeem')! as Map<String, dynamic>;
      expect(sent['offer_id'], 2);
      expect(sent['items'], [
        {'product_id': 2, 'quantity': 2},
      ]);
      expect(sent.containsKey('purchase_minor'), isFalse);
      expect(sent['coupon_code'], 'RENTREE-2026');
    });
  });

  group('RedemptionInputModel.estimateDiscount', () {
    const prices = {1: 1250000, 2: 350000};

    int? estimate(Map<String, dynamic> offer, RedemptionInputModel input) =>
        input.estimateDiscount(_offer(offer), prices);

    test('on the whole purchase', () {
      const purchase = RedemptionInputModel(purchaseMinor: 250000);
      expect(estimate(offerJson(), purchase), 37500);
      expect(
        estimate(offerJson(type: 'fixed', value: 100000), purchase),
        100000,
      );
      // Never more than the purchase, nor than the cap.
      expect(
        estimate(
          offerJson(type: 'fixed', value: 100000),
          const RedemptionInputModel(purchaseMinor: 60000),
        ),
        60000,
      );
      expect(estimate(offerJson(capMinor: 20000), purchase), 20000);
    });

    test('on a product', () {
      const mice = RedemptionInputModel(items: {2: 2});
      expect(
        estimate(
          offerJson(type: 'special_price', value: 290000, productId: 2),
          mice,
        ),
        120000,
      );
      expect(
        estimate(
          offerJson(type: 'product_percentage', value: 5000, productId: 2),
          mice,
        ),
        350000,
      );
      expect(
        estimate(
          offerJson(type: 'product_fixed', value: 50000, productId: 2),
          mice,
        ),
        100000,
      );
    });

    test('buy X, get Y', () {
      final offer = offerJson(
        type: 'buy_get',
        value: null,
        productId: 2,
        buyQuantity: 2,
        freeQuantity: 1,
      );
      expect(
        estimate(offer, const RedemptionInputModel(items: {2: 3})),
        350000,
      );
      expect(
        estimate(offer, const RedemptionInputModel(items: {2: 5})),
        350000,
      );
      expect(
        estimate(offer, const RedemptionInputModel(items: {2: 6})),
        700000,
      );
    });

    test('a bundle', () {
      final offer = offerJson(
        type: 'bundle',
        value: 1500000,
        items: [
          {'product_id': 1, 'quantity': 1},
          {'product_id': 2, 'quantity': 1},
        ],
      );
      expect(
        estimate(offer, const RedemptionInputModel(items: {1: 2, 2: 2})),
        200000,
      );
    });

    test('unknown for a gift or a missing price', () {
      expect(
        estimate(
          offerJson(type: 'descriptive', value: null),
          const RedemptionInputModel(purchaseMinor: 250000),
        ),
        isNull,
      );
      expect(
        estimate(
          offerJson(type: 'special_price', value: 290000, productId: 9),
          const RedemptionInputModel(items: {9: 1}),
        ),
        isNull,
      );
    });
  });

  test('RedemptionForm asks what each kind of discount needs', () {
    final percentage = _offer(offerJson());
    final special = _offer(
      offerJson(type: 'special_price', value: 290000, productId: 2),
    );
    final buyGet = _offer(
      offerJson(
        type: 'buy_get',
        value: null,
        productId: 2,
        buyQuantity: 2,
        freeQuantity: 1,
      ),
    );
    final bundle = _offer(
      offerJson(
        type: 'bundle',
        value: 1500000,
        items: [
          {'product_id': 1, 'quantity': 1},
          {'product_id': 2, 'quantity': 2},
        ],
      ),
    );

    expect(RedemptionForm.asksAmount(percentage), isTrue);
    expect(RedemptionForm.asksItems(percentage), isFalse);
    expect(RedemptionForm.asksAmount(special), isFalse);
    expect(RedemptionForm.asksItems(special), isTrue);
    expect(RedemptionForm.startQuantity(buyGet), 3);
    expect(RedemptionForm.itemsOf(special, 2), {2: 2});
    expect(RedemptionForm.itemsOf(bundle, 2), {1: 2, 2: 4});
  });

  group('screen', () {
    Future<void> open(WidgetTester tester) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(storeApp(AppCubits(apis), home: const _Opener()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the member and applies the chosen discount', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('Validation du membre'), findsOneWidget);
      expect(find.text('Soundous Bel'), findsOneWidget);
      expect(find.text('Membre actif'), findsOneWidget);
      expect(find.text('Identité vérifiée via QR'), findsOneWidget);
      expect(find.text('Choisissez la promotion'), findsOneWidget);
      expect(find.text('Rentrée scolaire'), findsOneWidget);
      expect(find.text('Souris à prix réduit'), findsOneWidget);
      expect(find.text('Black Friday'), findsNothing);
      expect(find.textContaining('Coût en pièces : '), findsNWidgets(2));

      await tester.tap(find.text('Rentrée scolaire'));
      await tester.pumpAndSettle();
      final amount = find.byType(TextFormField).first;
      await tester.ensureVisible(amount);
      await tester.enterText(amount, '2500');
      await tester.pumpAndSettle();
      expect(find.text('À payer'), findsOneWidget);

      await tester.tap(find.text('APPLIQUER LA PROMOTION'));
      await tester.pumpAndSettle();

      final sent = apis.memberApi.sent('redeem')! as Map<String, dynamic>;
      expect(sent['offer_id'], 1);
      expect(sent['expected_coin_cost'], 50);
      expect(sent['purchase_minor'], 250000);
      expect(find.text('Promotion appliquée'), findsOneWidget);

      await tester.tap(find.text('TERMINÉ'));
      await tester.pumpAndSettle();

      expect(find.byType(MemberValidationScreen), findsNothing);
      expect(_result?.offerTitle, 'Rentrée scolaire');
    });

    testWidgets('the purchase amount is needed', (tester) async {
      await open(tester);

      await tester.tap(find.text('Rentrée scolaire'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLIQUER LA PROMOTION'));
      await tester.pumpAndSettle();

      expect(find.text('Obligatoire'), findsOneWidget);
      expect(apis.memberApi.count('redeem'), 0);
    });

    testWidgets("the API's refusal of a discount is shown", (tester) async {
      apis.memberApi.answers['redeem'] = apiResponse(422, {
        'message': 'Ce membre a déjà utilisé cette promotion.',
      });
      await open(tester);

      await tester.tap(find.text('Rentrée scolaire'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '2500');
      await tester.tap(find.text('APPLIQUER LA PROMOTION'));
      await tester.pumpAndSettle();

      expect(
        find.text('Ce membre a déjà utilisé cette promotion.'),
        findsOneWidget,
      );
      expect(find.byType(MemberValidationScreen), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('a refused card says why and goes back to scanning', (
      tester,
    ) async {
      apis.memberApi.answers['verifyCard'] = expiredCodeResponse();
      await open(tester);

      expect(find.text("La carte n'a pas pu être vérifiée"), findsOneWidget);
      expect(find.text('Code de carte invalide ou expiré.'), findsOneWidget);
      // Trying again can't help: the member shows a new code.
      expect(find.text('Réessayer'), findsNothing);

      await tester.tap(find.text('Scanner à nouveau'));
      await tester.pumpAndSettle();
      expect(find.byType(MemberValidationScreen), findsNothing);
      expect(_result, isNull);
    });

    testWidgets('a blocked card says so', (tester) async {
      apis.memberApi.answers['verifyCard'] = apiResponse(422, {
        'message': 'Cette carte de membre est bloquée.',
      });
      await open(tester);

      expect(find.text('Cette carte de membre est bloquée.'), findsOneWidget);
      expect(find.text('Scanner à nouveau'), findsOneWidget);
    });

    testWidgets('an unknown card is named so', (tester) async {
      apis.memberApi.answers['verifyCard'] = apiResponse(404, {
        'message': 'Not found.',
      });
      await open(tester);

      expect(
        find.text("Aucun membre n'a cette carte. Scannez-la de nouveau."),
        findsOneWidget,
      );
    });

    testWidgets('without a connection, Retry checks the card again', (
      tester,
    ) async {
      apis.memberApi.answers['verifyCard'] = noConnection();
      await open(tester);
      expect(find.text("La carte n'a pas pu être vérifiée"), findsOneWidget);

      apis.memberApi.answers['verifyCard'] = cardResponse();
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();

      expect(find.text('Soundous Bel'), findsOneWidget);
    });

    testWidgets('no live discount here says so', (tester) async {
      apis.discountsApi.answers['offers'] = offersResponse([
        offerJson(status: 'pending'),
      ]);
      await open(tester);

      expect(find.text('Aucune promotion à appliquer ici'), findsOneWidget);
      expect(find.text('APPLIQUER LA PROMOTION'), findsNothing);
    });

    testWidgets('a changed coin cost is shown before applying again', (
      tester,
    ) async {
      apis.memberApi.answers['redeem'] = apiResponse(409, {
        'message': 'Le nombre de points requis a changé.',
      });
      await open(tester);
      await tester.tap(find.text('Rentrée scolaire'));
      await tester.pumpAndSettle();
      final amount = find.byType(TextFormField).first;
      await tester.ensureVisible(amount);
      await tester.enterText(amount, '2500');
      await tester.pumpAndSettle();

      // An administrator set a new cost meanwhile.
      apis.discountsApi.answers['offers'] = offersResponse([
        offerJson(coinCost: 80, version: 2),
      ]);
      await tester.tap(find.text('APPLIQUER LA PROMOTION'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Le coût en pièces de cette promotion vient de changer. '
          'Vérifiez-le et appliquez à nouveau.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('80'), findsOneWidget);
      expect(find.byType(MemberValidationScreen), findsOneWidget);

      // The next try sends the new cost, with a new key.
      final first = apis.memberApi.sent('redeem')! as Map<String, dynamic>;
      apis.memberApi.answers['redeem'] = dataResponse(
        redemptionJson(),
        status: 201,
      );
      await tester.tap(find.text('APPLIQUER LA PROMOTION'));
      await tester.pumpAndSettle();
      final second = apis.memberApi.sent('redeem')! as Map<String, dynamic>;
      expect(second['expected_coin_cost'], 80);
      expect(second['idempotency_key'], isNot(first['idempotency_key']));
      await waitForToasts(tester);
    });

    testWidgets('a discount without a coin cost is left out', (tester) async {
      // The API refuses to apply it until an administrator sets one.
      apis.discountsApi.answers['offers'] = offersResponse([
        offerJson(coinCost: null),
      ]);
      await open(tester);

      expect(find.text('Aucune promotion à appliquer ici'), findsOneWidget);
    });
  });
}
