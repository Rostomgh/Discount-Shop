import 'package:discount_shop/core/extensions/price.dart';
import 'package:discount_shop/features/history/logic/history_cubit.dart';
import 'package:discount_shop/features/history/model/redemption_model.dart';
import 'package:discount_shop/features/history/screen/history_screen.dart';
import 'package:discount_shop/features/history/widget/transaction_card.dart';
import 'package:discount_shop/features/history/widget/transaction_list.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_auth_api.dart';
import 'helpers/fake_history_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

/// What FakeHistoryApi.redemptions keeps of each call.
typedef _PageCall = ({int page, String? date});

void main() {
  late FakeApis apis;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    apis = useFakeApis();
    useDesignScreen();
  });

  group('HistoryCubit', () {
    late HistoryCubit cubit;

    setUp(() => cubit = HistoryCubit(apis.history));

    List<String> shownTitles() => (cubit.state as HistoryLoaded).redemptions
        .map((r) => r.offerTitle)
        .toList();

    test('loads the discounts applied in the store', () async {
      await cubit.load();

      final loaded = cubit.state as HistoryLoaded;
      expect(shownTitles(), ['Rentrée scolaire', 'Souris à prix réduit']);
      expect(loaded.total, 2);
      expect(loaded.date, isNull);
      final first = loaded.redemptions.first;
      expect(first.purchaseMinor, 250000);
      expect(first.discountMinor, 37500);
      expect(first.paidMinor, 212500);
      expect(first.isCancellable, isTrue);
      final mice = loaded.redemptions.last.lines.single;
      expect((mice.productName, mice.quantity), ('Souris sans fil', 2));
      expect((apis.historyApi.sent('redemptions')! as _PageCall).page, 1);
    });

    test('a failed load keeps the reason', () async {
      apis.historyApi.answers['redemptions'] = apiResponse(403, {
        'message': 'This action is unauthorized.',
      });
      await cubit.load();

      final error = (cubit.state as HistoryError).error as ApiException;
      expect(error.type, ApiErrorType.forbidden);
    });

    test('selectDate asks the API for that day', () async {
      await cubit.load();
      apis.historyApi.answers['redemptions'] = redemptionsResponse([
        redemptionJson(),
      ]);

      await cubit.selectDate(DateTime(2026, 12, 3, 18, 30));

      final loaded = cubit.state as HistoryLoaded;
      expect(loaded.date, DateTime(2026, 12, 3));
      expect(loaded.total, 1);
      expect(
        (apis.historyApi.sent('redemptions')! as _PageCall).date,
        '2026-12-03',
      );

      apis.historyApi.answers['redemptions'] = redemptionsResponse();
      await cubit.selectDate(null);
      expect((cubit.state as HistoryLoaded).date, isNull);
      expect((apis.historyApi.sent('redemptions')! as _PageCall).date, isNull);
    });

    test('a failed day filter goes back to the list shown', () async {
      await cubit.load();
      apis.historyApi.answers['redemptions'] = noConnection();

      await expectLater(
        cubit.selectDate(DateTime(2026, 12, 3)),
        throwsA(isA<ApiException>()),
      );

      final loaded = cubit.state as HistoryLoaded;
      expect(loaded.date, isNull);
      expect(loaded.filtering, isFalse);
      expect(shownTitles(), hasLength(2));
    });

    test('loadMore adds the next page', () async {
      apis.historyApi.answers['redemptions'] = (Object? sent) =>
          (sent! as _PageCall).page == 1
          ? redemptionsResponse(null, 1, 2)
          : redemptionsResponse(
              [
                redemptionJson(
                  id: '9d4c1f6e-0003-4000-8000-000000000003',
                  title: 'Black Friday',
                  createdAt: DateTime.now().subtract(const Duration(days: 3)),
                ),
              ],
              2,
              2,
            );
      await cubit.load();

      await cubit.loadMore();

      expect(shownTitles(), [
        'Rentrée scolaire',
        'Souris à prix réduit',
        'Black Friday',
      ]);
      expect((cubit.state as HistoryLoaded).hasMore, isFalse);
    });

    test('addRedemption puts a new one first, once', () async {
      await cubit.load();
      final redemption = RedemptionModel.fromJson(
        redemptionJson(
          id: '9d4c1f6e-0009-4000-8000-000000000009',
          title: 'Café offert',
          createdAt: DateTime.now(),
        ),
      );

      cubit.addRedemption(redemption);
      cubit.addRedemption(redemption);

      expect(shownTitles().first, 'Café offert');
      expect((cubit.state as HistoryLoaded).total, 3);
    });

    test('addRedemption leaves another day alone', () async {
      await cubit.load();
      await cubit.selectDate(DateTime(2026, 1, 15));

      cubit.addRedemption(
        RedemptionModel.fromJson(
          redemptionJson(
            id: '9d4c1f6e-0009-4000-8000-000000000009',
            title: 'Café offert',
            createdAt: DateTime.now(),
          ),
        ),
      );

      expect(shownTitles(), isNot(contains('Café offert')));
    });

    test('cancel sends the reason and shows the cancelled one', () async {
      apis.historyApi.answers['cancel'] = dataResponse(
        redemptionJson(
          status: 'cancelled',
          cancellationReason: 'Erreur de montant',
        ),
      );
      await cubit.load();
      final first = (cubit.state as HistoryLoaded).redemptions.first;

      final cancelled = await cubit.cancel(first, 'Erreur de montant');

      expect(apis.historyApi.sent('cancel'), (
        id: first.id,
        reason: 'Erreur de montant',
      ));
      expect(cancelled.isCancelled, isTrue);
      final loaded = cubit.state as HistoryLoaded;
      expect(loaded.redemptions.first.isCancelled, isTrue);
      expect(loaded.redemptions.first.isCancellable, isFalse);
      expect(loaded.busy, isEmpty);
    });

    test('a refused cancel keeps the transaction', () async {
      apis.historyApi.answers['cancel'] = apiResponse(422, {
        'message': "Le délai d'annulation est dépassé.",
      });
      await cubit.load();
      final first = (cubit.state as HistoryLoaded).redemptions.first;

      await expectLater(
        cubit.cancel(first, 'Erreur'),
        throwsA(isA<ApiException>()),
      );

      final loaded = cubit.state as HistoryLoaded;
      expect(loaded.redemptions.first.isCancelled, isFalse);
      expect(loaded.busy, isEmpty);
    });
  });

  group('RedemptionModel', () {
    test('reads a title in several languages', () {
      final redemption = RedemptionModel.fromJson({
        ...redemptionJson(),
        'offer_snapshot': {
          'title': {'fr': 'Café offert', 'en': 'Free coffee'},
          'type': 'descriptive',
        },
        'purchase_minor': null,
        'discount_minor': null,
      });
      expect(redemption.offerTitle, 'Café offert');
      expect(redemption.paidMinor, isNull);
    });

    test('can be cancelled for 15 minutes', () {
      RedemptionModel at(Duration ago) => RedemptionModel.fromJson(
        redemptionJson(createdAt: DateTime.now().subtract(ago)),
      );
      expect(at(const Duration(minutes: 14)).isCancellable, isTrue);
      expect(at(const Duration(minutes: 16)).isCancellable, isFalse);
    });
  });

  test('matches searches the title, the products, the code and amounts', () {
    final redemption = RedemptionModel.fromJson(
      redemptionJson(
        couponCode: 'RENTREE-2026',
        lines: [
          {
            'product_id': 2,
            'product_name': 'Souris sans fil',
            'quantity': 1,
            'unit_price_minor': 350000,
            'line_total_minor': 350000,
          },
        ],
      ),
    );
    expect(TransactionList.matches(redemption, 'rentrée'), isTrue);
    expect(TransactionList.matches(redemption, 'SOURIS'), isTrue);
    expect(TransactionList.matches(redemption, 'rentree-2026'), isTrue);
    expect(TransactionList.matches(redemption, '2500'), isTrue);
    expect(TransactionList.matches(redemption, 'clavier'), isFalse);
    expect(TransactionList.matches(redemption, ' '), isTrue);
  });

  test('asSignedPrice shows the sign', () {
    String plain(String s) => s
        .replaceAll(String.fromCharCode(0x2066), '')
        .replaceAll(String.fromCharCode(0x2069), '')
        .replaceAll(String.fromCharCode(0xA0), ' ');
    expect(plain(450.asSignedPrice), '+450');
    expect(plain((-18500).asSignedPrice), '-18 500');
  });

  group('screen', () {
    Future<AppCubits> open(WidgetTester tester) async {
      addTearDown(tester.view.reset);
      final cubits = AppCubits(apis);
      await cubits.profile.load();
      await tester.pumpWidget(
        storeApp(cubits, home: const Scaffold(body: HistoryScreen())),
      );
      await tester.pumpAndSettle();
      return cubits;
    }

    testWidgets('shows the discounts applied, with their branch', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('Historique des transactions'), findsOneWidget);
      expect(find.byType(TransactionCard), findsNWidgets(2));
      expect(find.text('Rentrée scolaire'), findsOneWidget);
      expect(find.text('Souris à prix réduit'), findsOneWidget);
      // The store has several branches: each card names its own.
      expect(find.text('Sidi Bel Abbès - Centre'), findsNWidgets(2));
      expect(find.textContaining("Aujourd'hui"), findsOneWidget);
      expect(find.textContaining('Hier'), findsOneWidget);
    });

    testWidgets('searching filters the list', (tester) async {
      await open(tester);

      await tester.enterText(find.byType(TextField), 'souris');
      await tester.pumpAndSettle();
      expect(find.byType(TransactionCard), findsOneWidget);
      expect(find.text('Souris à prix réduit'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(
        find.text('Aucune transaction ne correspond à votre recherche'),
        findsOneWidget,
      );
    });

    testWidgets('a recent transaction can be cancelled with a reason', (
      tester,
    ) async {
      apis.historyApi.answers['cancel'] = dataResponse(
        redemptionJson(
          status: 'cancelled',
          cancellationReason: 'Erreur de montant',
        ),
      );
      await open(tester);

      await tester.tap(find.text('Rentrée scolaire'));
      await tester.pumpAndSettle();
      expect(
        find.text('Une transaction peut être annulée dans les 15 minutes.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Annuler la transaction'));
      await tester.pumpAndSettle();

      expect(find.text('Annuler cette transaction ?'), findsOneWidget);
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Erreur de montant',
      );
      await tester.pump();
      await tester.tap(find.text('Annuler la transaction'));
      await tester.pumpAndSettle();

      expect(
        (apis.historyApi.sent('cancel')! as ({String id, String reason}))
            .reason,
        'Erreur de montant',
      );
      expect(find.text('Transaction annulée'), findsOneWidget);
      expect(find.textContaining('Annulée'), findsOneWidget);
      await waitForToasts(tester);
    });

    testWidgets('an old transaction can no longer be cancelled', (
      tester,
    ) async {
      await open(tester);

      await tester.tap(find.text('Souris à prix réduit'));
      await tester.pumpAndSettle();

      // "2 × Souris sans fil", the quantity isolated for Arabic.
      expect(find.textContaining('× Souris sans fil'), findsOneWidget);
      expect(find.text('Annuler la transaction'), findsNothing);
    });

    testWidgets('without the permission, the history stays closed', (
      tester,
    ) async {
      apis.profileApi.answers['storeContext'] = storeContextResponse(
        owner: false,
        permissions: ['redeem'],
      );
      await open(tester);

      expect(
        find.text("Votre compte ne peut pas voir l'historique de ce magasin"),
        findsOneWidget,
      );
      expect(find.byType(TransactionCard), findsNothing);
    });
  });
}
