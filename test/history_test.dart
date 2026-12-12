import 'dart:convert';

import 'package:discount_shop/core/constant/enums.dart';
import 'package:discount_shop/core/extensions/price.dart';
import 'package:discount_shop/features/history/logic/history_cubit.dart';
import 'package:discount_shop/features/history/model/history_filter_model.dart';
import 'package:discount_shop/features/history/model/redemption_model.dart';
import 'package:discount_shop/features/history/screen/history_screen.dart';
import 'package:discount_shop/features/history/widget/history_filter_button.dart';
import 'package:discount_shop/features/history/widget/transaction_card.dart';
import 'package:discount_shop/features/history/widget/transaction_list.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:discount_shop/shared/widgets/select_chip.dart';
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
typedef _PageCall = ({int page, Map<String, dynamic> filter});

/// The days [from] to [to] (one day without [to]).
HistoryFilterModel _days(DateTime from, [DateTime? to]) =>
    HistoryFilterModel(from: from, to: to ?? from);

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
      expect(loaded.filter.isEmpty, isTrue);
      final first = loaded.redemptions.first;
      expect(first.purchaseMinor, 250000);
      expect(first.discountMinor, 37500);
      expect(first.paidMinor, 212500);
      expect(first.isCancellable, isTrue);
      final mice = loaded.redemptions.last.lines.single;
      expect((mice.productName, mice.quantity), ('Souris sans fil', 2));
      expect((apis.historyApi.sent('redemptions')! as _PageCall).page, 1);
      expect((apis.historyApi.sent('redemptions')! as _PageCall).filter, {});
    });

    test('a failed load keeps the reason', () async {
      apis.historyApi.answers['redemptions'] = apiResponse(403, {
        'message': 'This action is unauthorized.',
      });
      await cubit.load();

      final error = (cubit.state as HistoryError).error as ApiException;
      expect(error.type, ApiErrorType.forbidden);
    });

    test('applyFilter asks the API for the filtered history', () async {
      await cubit.load();
      apis.historyApi.answers['redemptions'] = redemptionsResponse([
        redemptionJson(),
      ]);
      Map<String, dynamic> sentFilter() =>
          (apis.historyApi.sent('redemptions')! as _PageCall).filter;

      await cubit.applyFilter(_days(DateTime(2026, 12, 3)));
      final loaded = cubit.state as HistoryLoaded;
      expect(loaded.filter, _days(DateTime(2026, 12, 3)));
      expect(loaded.total, 1);
      expect(sentFilter(), {'date': '2026-12-03'});

      await cubit.applyFilter(
        _days(
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 10),
        ).withStatus(RedemptionStatus.cancelled).withBranch(2),
      );
      expect(sentFilter(), {
        'from': '2026-12-01',
        'to': '2026-12-10',
        'status': 'cancelled',
        'branch_id': 2,
      });

      apis.historyApi.answers['redemptions'] = redemptionsResponse();
      await cubit.applyFilter(const HistoryFilterModel());
      expect((cubit.state as HistoryLoaded).filter.isEmpty, isTrue);
      expect(sentFilter(), {});
      expect(shownTitles(), hasLength(2));
    });

    test('a failed filter goes back to the list shown', () async {
      await cubit.load();
      apis.historyApi.answers['redemptions'] = noConnection();

      await expectLater(
        cubit.applyFilter(_days(DateTime(2026, 12, 3))),
        throwsA(isA<ApiException>()),
      );

      final loaded = cubit.state as HistoryLoaded;
      expect(loaded.filter.isEmpty, isTrue);
      expect(loaded.filtering, isFalse);
      expect(shownTitles(), hasLength(2));
    });

    test('loadMore keeps the filter', () async {
      await cubit.load();
      apis.historyApi.answers['redemptions'] = redemptionsResponse(null, 1, 2);
      await cubit.applyFilter(
        const HistoryFilterModel(status: RedemptionStatus.completed),
      );

      await cubit.loadMore();

      final sent = apis.historyApi.sent('redemptions')! as _PageCall;
      expect(sent.page, 2);
      expect(sent.filter, {'status': 'completed'});
    });

    test('export gets the filtered history as CSV', () async {
      await cubit.load();
      await cubit.applyFilter(
        const HistoryFilterModel(status: RedemptionStatus.cancelled),
      );

      final file = await cubit.export();

      expect(utf8.decode(file), exportCsv);
      expect(apis.historyApi.sent('export'), {'status': 'cancelled'});
    });

    test('a refused export says why', () async {
      await cubit.load();
      apis.historyApi.answers['export'] = bytesError(422, {
        'message': 'Trop de transactions à exporter.',
      });

      final error = await cubit.export().then<Object?>(
        (_) => null,
        onError: (Object e) => e,
      );

      expect(error, isA<ApiException>());
      final refused = error! as ApiException;
      expect(refused.type, ApiErrorType.validation);
      expect(refused.serverMessage, 'Trop de transactions à exporter.');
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
      await cubit.applyFilter(_days(DateTime(2026, 1, 15)));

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

  group('HistoryFilterModel', () {
    final today = DateTime(2026, 12, 10, 15, 30);

    test('periods count back from today', () {
      const all = HistoryFilterModel();
      expect(all.period(today), HistoryPeriod.all);
      expect(all.isEmpty, isTrue);
      expect(all.count, 0);

      final week = all.withPreset(HistoryPeriod.week, today);
      expect(
        (week.from, week.to),
        (DateTime(2026, 12, 4), DateTime(2026, 12, 10)),
      );
      expect(week.period(today), HistoryPeriod.week);
      expect(week.toQuery(), {'from': '2026-12-04', 'to': '2026-12-10'});

      final yesterday = all.withPreset(HistoryPeriod.yesterday, today);
      expect(yesterday.period(today), HistoryPeriod.yesterday);
      expect(yesterday.toQuery(), {'date': '2026-12-09'});
      expect(
        all.withPreset(HistoryPeriod.month, today).from,
        DateTime(2026, 11, 11),
      );

      final chosen = all.withPeriod(
        DateTime(2026, 11, 2, 9),
        DateTime(2026, 11, 5),
      );
      expect(chosen.period(today), HistoryPeriod.custom);
      expect(chosen.from, DateTime(2026, 11, 2));
    });

    test('counts the filters and names the export', () {
      final filter = _days(
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 10),
      ).withStatus(RedemptionStatus.completed).withBranch(3);
      expect(filter.count, 3);
      expect(filter.exportName, 'transactions_2026-12-01_2026-12-10.csv');
      expect(
        _days(DateTime(2026, 12, 3)).exportName,
        'transactions_2026-12-03.csv',
      );
      expect(const HistoryFilterModel().exportName, 'transactions.csv');
      expect(filter.withStatus(null).withBranch(null).count, 1);

      // One discount: the API's offer_id, kept by the other choices.
      final discount = filter.withOffer(2);
      expect(discount.count, 4);
      expect(discount.toQuery(), {
        'from': '2026-12-01',
        'to': '2026-12-10',
        'status': 'completed',
        'branch_id': 3,
        'offer_id': 2,
      });
      expect(discount.withStatus(null).withBranch(null).offerId, 2);
      expect(discount.withPreset(HistoryPeriod.all, DateTime.now()).offerId, 2);
      expect(discount == filter.withOffer(2), isTrue);
      expect(discount == filter, isFalse);
      expect(const HistoryFilterModel(offerId: 2).isEmpty, isFalse);
      expect(discount.withOffer(null), filter);
    });

    test('includes keeps what the filter shows', () {
      RedemptionModel redemption({
        String status = 'completed',
        int branchId = 1,
        int offerId = 1,
        DateTime? createdAt,
      }) => RedemptionModel.fromJson(
        redemptionJson(
          status: status,
          branchId: branchId,
          offerId: offerId,
          createdAt: createdAt ?? DateTime(2026, 12, 5, 23, 59),
        ),
      );
      final filter = _days(DateTime(2026, 12, 1), DateTime(2026, 12, 5));

      expect(filter.includes(redemption()), isTrue);
      expect(
        filter.includes(redemption(createdAt: DateTime(2026, 12, 6, 0, 1))),
        isFalse,
      );
      expect(
        filter.withStatus(RedemptionStatus.cancelled).includes(redemption()),
        isFalse,
      );
      expect(filter.withBranch(2).includes(redemption()), isFalse);
      expect(filter.withBranch(2).includes(redemption(branchId: 2)), isTrue);
      expect(filter.withOffer(2).includes(redemption()), isFalse);
      expect(filter.withOffer(2).includes(redemption(offerId: 2)), isTrue);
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

    testWidgets('the filters ask the API and show what is filtered', (
      tester,
    ) async {
      await open(tester);
      Map<String, dynamic> sentFilter() =>
          (apis.historyApi.sent('redemptions')! as _PageCall).filter;

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Filtres'), findsOneWidget);
      // The store has several branches: each one can be chosen.
      expect(find.text('Toutes les agences'), findsOneWidget);
      await tester.tap(find.text('7 derniers jours'));
      await tester.tap(find.text('Annulées'));
      await tester.pump();
      await tester.tap(find.text('AFFICHER LES RÉSULTATS'));
      await tester.pumpAndSettle();

      final today = DateTime.now();
      String day(DateTime date) =>
          '${date.year}-${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
      expect(sentFilter(), {
        'from': day(today.subtract(const Duration(days: 6))),
        'to': day(today),
        'status': 'cancelled',
      });
      expect(find.text('7 derniers jours'), findsOneWidget);
      expect(find.text('Annulées'), findsOneWidget);
      // The filter button counts the two filters.
      expect(
        tester
            .widget<HistoryFilterButton>(find.byType(HistoryFilterButton))
            .count,
        2,
      );

      await tester.tap(find.text('Effacer les filtres'));
      await tester.pumpAndSettle();
      expect(sentFilter(), {});
      expect(find.text('Transactions récentes'), findsOneWidget);
      expect(find.text('Effacer les filtres'), findsNothing);
    });

    testWidgets('a branch can be chosen in the filters', (tester) async {
      apis.historyApi.answers['redemptions'] = (Object? sent) =>
          (sent! as _PageCall).filter.isEmpty
          ? redemptionsResponse()
          : redemptionsResponse([]);
      await open(tester);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(SelectChip, 'Sidi Bel Abbès - Centre'),
      );
      await tester.pump();
      await tester.tap(find.text('AFFICHER LES RÉSULTATS'));
      await tester.pumpAndSettle();

      expect((apis.historyApi.sent('redemptions')! as _PageCall).filter, {
        'branch_id': 1,
      });
      expect(
        find.text('Aucune transaction ne correspond à ces filtres'),
        findsOneWidget,
      );
      expect(find.text('Sidi Bel Abbès - Centre'), findsOneWidget);
    });

    testWidgets('a discount can be chosen in the filters', (tester) async {
      apis.historyApi.answers['redemptions'] = (Object? sent) =>
          (sent! as _PageCall).filter.isEmpty
          ? redemptionsResponse()
          : redemptionsResponse([]);
      final cubits = await open(tester);
      // Loaded by the home tab in the app.
      await cubits.discounts.load();
      await tester.pumpAndSettle();
      Finder chip(String label) =>
          find.widgetWithText(SelectChip, label, skipOffstage: false);
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      // The approved ones: "Black Friday" waits for review, so it was
      // never applied.
      expect(chip('Toutes les promotions'), findsOneWidget);
      expect(chip('Rentrée scolaire'), findsOneWidget);
      expect(chip('Black Friday'), findsNothing);
      await tap(chip('Souris à prix réduit'));
      await tap(find.text('AFFICHER LES RÉSULTATS'));

      expect((apis.historyApi.sent('redemptions')! as _PageCall).filter, {
        'offer_id': 2,
      });
      expect(
        find.text('Aucune transaction ne correspond à ces filtres'),
        findsOneWidget,
      );
      // Under the title, what is filtered.
      expect(find.text('Souris à prix réduit'), findsOneWidget);
      expect(
        tester
            .widget<HistoryFilterButton>(find.byType(HistoryFilterButton))
            .count,
        1,
      );
    });

    testWidgets('Export shares the filtered history as a CSV file', (
      tester,
    ) async {
      final cubits = await open(tester);
      await cubits.history.applyFilter(
        _days(DateTime(2026, 12, 1), DateTime(2026, 12, 10)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Exporter (CSV)'));
      await tester.pumpAndSettle();

      expect(apis.historyApi.sent('export'), {
        'from': '2026-12-01',
        'to': '2026-12-10',
      });
      final shared = apis.fileSharer.shared.single;
      expect(shared.name, 'transactions_2026-12-01_2026-12-10.csv');
      expect(shared.mimeType, 'text/csv');
      expect(apis.fileSharer.lastText, exportCsv);
    });

    testWidgets('a refused export shows the reason', (tester) async {
      apis.historyApi.answers['export'] = bytesError(422, {
        'message': 'Trop de transactions à exporter. Affinez les filtres.',
      });
      await open(tester);

      await tester.tap(find.text('Exporter (CSV)'));
      await tester.pumpAndSettle();

      expect(
        find.text('Trop de transactions à exporter. Affinez les filtres.'),
        findsOneWidget,
      );
      expect(apis.fileSharer.shared, isEmpty);
      await waitForToasts(tester);
    });

    testWidgets('an empty history has nothing to export', (tester) async {
      apis.historyApi.answers['redemptions'] = redemptionsResponse([]);
      await open(tester);

      await tester.tap(find.text('Exporter (CSV)'));
      await tester.pumpAndSettle();

      expect(find.text('Aucune transaction à exporter'), findsOneWidget);
      expect(apis.historyApi.count('export'), 0);
      await waitForToasts(tester);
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
      expect(find.text('Exporter (CSV)'), findsNothing);
    });
  });
}
