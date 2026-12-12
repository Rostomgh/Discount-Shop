import 'package:discount_shop/core/constant/enums.dart';
import 'package:discount_shop/core/extensions/date.dart';
import 'package:discount_shop/features/history/screen/history_screen.dart';
import 'package:discount_shop/features/statistics/logic/statistics_cubit.dart';
import 'package:discount_shop/features/statistics/model/statistics_filter_model.dart';
import 'package:discount_shop/features/statistics/screen/statistics_screen.dart';
import 'package:discount_shop/features/statistics/widget/breakdown_section.dart';
import 'package:discount_shop/features/statistics/widget/statistics_filters.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:discount_shop/shared/widgets/select_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_auth_api.dart';
import 'helpers/fake_statistics_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

// The store's statistics: the figures of a period, the busiest hours and
// the discounts (or branches) compared.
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

  /// What the last statistics call asked.
  Map<String, dynamic> sent() =>
      apis.statisticsApi.sent('statistics')! as Map<String, dynamic>;

  /// [days] days up to today, as the API writes them.
  ({String from, String to}) lastDays(int days) {
    final today = DateTime.now();
    return (
      from: DateUtils.addDaysToDate(today, 1 - days).asApiDay,
      to: today.asApiDay,
    );
  }

  group('StatisticsCubit', () {
    late StatisticsCubit cubit;

    setUp(() {
      cubit = StatisticsCubit(
        apis.statistics,
        today: DateTime(2026, 12, 10, 15, 30),
      );
    });

    test('loads the last 30 days with the discounts compared', () async {
      await cubit.load();

      expect(sent(), {
        'from': '2026-11-11',
        'to': '2026-12-10',
        'group_by': 'offer',
      });
      final loaded = cubit.state as StatisticsLoaded;
      final summary = loaded.statistics.summary;
      expect(summary.transactions, 42);
      expect(summary.uniqueMembers, 30);
      expect(summary.repeatMembers, 8);
      expect(summary.repeatRatePercent, 26.67);
      expect(summary.totalDiscountMinor, 1250000);
      expect(loaded.statistics.hourly, hasLength(24));
      expect(loaded.statistics.hourly[18], 12);
      expect(loaded.statistics.peakHours, [18]);
      expect(loaded.rows.map((row) => row.name), ['Rentrée scolaire', null]);
      expect(loaded.hasMore, isFalse);
    });

    test('loadMore adds the comparison\'s next page', () async {
      apis.statisticsApi.answers['statistics'] = (Object? query) {
        final sent = query! as Map<String, dynamic>;
        return dataResponse(
          statisticsJson(
            group: sent['group_by'] as String,
            page: sent['page'] as int? ?? 1,
            pages: 2,
          ),
        );
      };
      await cubit.load();
      expect((cubit.state as StatisticsLoaded).hasMore, isTrue);

      await cubit.loadMore();

      expect(sent()['page'], 2);
      final loaded = cubit.state as StatisticsLoaded;
      expect(loaded.rows.map((row) => row.id), [1, 2, 3]);
      expect(loaded.hasMore, isFalse);
    });

    test('a period, a branch or a comparison asks the API again', () async {
      await cubit.load();

      await cubit.selectPeriod(StatisticsPeriod.week);
      final week = lastDays(7);
      expect(sent(), {'from': week.from, 'to': week.to, 'group_by': 'offer'});

      await cubit.selectBranch(2);
      expect(sent()['branch_id'], 2);

      await cubit.selectGroup(StatisticsGroup.branch);
      expect(sent(), {
        'from': week.from,
        'to': week.to,
        'branch_id': 2,
        'group_by': 'branch',
      });
      final loaded = cubit.state as StatisticsLoaded;
      expect(loaded.filter.group, StatisticsGroup.branch);
      expect(loaded.rows.first.name, 'Agence Centre');

      await cubit.selectDays(DateTime(2026, 1, 1), DateTime(2026, 3, 31, 20));
      expect(sent()['from'], '2026-01-01');
      expect(sent()['to'], '2026-03-31');
      expect(
        (cubit.state as StatisticsLoaded).filter.period,
        StatisticsPeriod.custom,
      );
    });

    test('a failed change keeps the figures shown', () async {
      await cubit.load();
      apis.statisticsApi.answers['statistics'] = noConnection();

      await expectLater(
        cubit.selectPeriod(StatisticsPeriod.year),
        throwsA(isA<ApiException>()),
      );

      final loaded = cubit.state as StatisticsLoaded;
      expect(loaded.filter.period, StatisticsPeriod.month);
      expect(loaded.reloading, isFalse);
      expect(loaded.statistics.summary.transactions, 42);
    });

    test('a failed load can be tried again', () async {
      apis.statisticsApi.answers['statistics'] = apiResponse(403, {
        'message': 'This action is unauthorized.',
      });
      await cubit.load();
      final error = (cubit.state as StatisticsError).error as ApiException;
      expect(error.type, ApiErrorType.forbidden);

      apis.statisticsApi.answers['statistics'] = dataResponse(
        statisticsJson(group: 'offer'),
      );
      await cubit.load();
      expect(cubit.state, isA<StatisticsLoaded>());
    });
  });

  test('a period covers its days, today included', () {
    final today = DateTime(2026, 12, 10, 8);
    final year = StatisticsFilterModel.of(StatisticsPeriod.year, today);
    expect(year.from, DateTime(2025, 12, 11));
    expect(StatisticsFilterModel.daysBetween(year.from, year.to), 365);
    final day = StatisticsFilterModel.of(StatisticsPeriod.today, today);
    expect(day.toQuery(), {
      'from': '2026-12-10',
      'to': '2026-12-10',
      'group_by': 'offer',
    });
    expect(
      StatisticsFilterModel.daysBetween(
        DateTime(2026, 1, 1),
        DateTime(2026, 12, 31),
      ),
      365,
    );
    expect(
      StatisticsFilterModel.daysBetween(
        DateTime(2024, 1, 1),
        DateTime(2024, 12, 31),
      ),
      StatisticsFilterModel.maxDays,
    );
  });

  group('screen', () {
    /// The statistics page with the app's cubits and routes, once loaded.
    Future<AppCubits> open(WidgetTester tester) async {
      addTearDown(tester.view.reset);
      final cubits = AppCubits(apis);
      await cubits.profile.load();
      await tester.pumpWidget(
        storeApp(
          cubits,
          home: BlocProvider(
            create: (_) => StatisticsCubit(apis.statistics),
            child: const StatisticsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return cubits;
    }

    /// Taps the chip [label] of the filters' [row] (0: the periods, 1: the
    /// branches), scrolled into view first.
    Future<void> tapChip(
      WidgetTester tester,
      String label, {
      int row = 0,
    }) async {
      await tester.scrollUntilVisible(
        find.text(label),
        150,
        scrollable: find
            .descendant(
              of: find.byType(StatisticsFilters),
              matching: find.byType(Scrollable),
            )
            .at(row),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    /// Scrolls down to the comparison.
    Future<void> showComparison(WidgetTester tester) async {
      await tester.scrollUntilVisible(
        find.byType(BreakdownSection),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the figures, the busiest hours and the comparison', (
      tester,
    ) async {
      await open(tester);

      expect(find.text('Statistiques'), findsOneWidget);
      final month = tester.widget<SelectChip>(
        find.widgetWithText(
          SelectChip,
          '30 derniers jours',
          skipOffstage: false,
        ),
      );
      expect(month.selected, isTrue);
      // The store has several branches: each one can be chosen.
      expect(find.text('Toutes les agences'), findsOneWidget);
      expect(find.text('Transactions'), findsOneWidget);
      expect(find.text('Membres revenus'), findsOneWidget);
      // The numbers are isolated for Arabic.
      expect(find.textContaining('42'), findsOneWidget);
      expect(find.textContaining('27%'), findsOneWidget);
      expect(find.textContaining('12'), findsWidgets);
      expect(find.text('Heures les plus actives'), findsOneWidget);
      expect(find.textContaining('18:00'), findsOneWidget);

      await showComparison(tester);
      expect(find.text('Par promotion'), findsOneWidget);
      expect(find.text('Par agence'), findsOneWidget);
      expect(find.text('Rentrée scolaire'), findsOneWidget);
      // The second discount was deleted since.
      expect(find.text('Promotion supprimée'), findsOneWidget);
    });

    testWidgets('a period, a branch or the branches compared load again', (
      tester,
    ) async {
      await open(tester);

      await tapChip(tester, '7 derniers jours');
      final week = lastDays(7);
      expect(sent()['from'], week.from);
      expect(sent()['to'], week.to);

      await tapChip(tester, 'Oran - Akid Lotfi', row: 1);
      expect(sent()['branch_id'], 2);

      await showComparison(tester);
      await tester.tap(find.text('Par agence'));
      await tester.pumpAndSettle();
      expect(sent()['group_by'], 'branch');
      expect(find.text('Agence Centre'), findsOneWidget);
    });

    testWidgets('a period without transactions says so', (tester) async {
      apis.statisticsApi.answers['statistics'] = dataResponse(
        statisticsJson(transactions: 0, group: 'offer', rows: []),
      );
      await open(tester);

      expect(find.text('Aucune transaction sur cette période'), findsOneWidget);
      expect(find.text('Heures les plus actives'), findsNothing);
    });

    testWidgets('transactions without an amount are explained', (tester) async {
      apis.statisticsApi.answers['statistics'] = dataResponse(
        statisticsJson(unpriced: 2, group: 'offer'),
      );
      await open(tester);

      expect(find.textContaining('transactions sans montant'), findsOneWidget);
    });

    testWidgets('an error can be tried again', (tester) async {
      apis.statisticsApi.answers['statistics'] = noConnection();
      await open(tester);

      expect(
        find.text('Impossible de charger les statistiques'),
        findsOneWidget,
      );
      apis.statisticsApi.answers['statistics'] = dataResponse(
        statisticsJson(group: 'offer'),
      );
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();

      expect(find.text('Heures les plus actives'), findsOneWidget);
    });

    testWidgets('a failed change keeps the figures and says why', (
      tester,
    ) async {
      await open(tester);
      apis.statisticsApi.answers['statistics'] = noConnection();

      await tapChip(tester, '12 derniers mois');

      expect(find.text('Heures les plus actives'), findsOneWidget);
      expect(
        find.text(
          'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
        ),
        findsOneWidget,
      );
      await waitForToasts(tester);
    });

    testWidgets('the history opens the statistics', (tester) async {
      addTearDown(tester.view.reset);
      final cubits = AppCubits(apis);
      await cubits.profile.load();
      await tester.pumpWidget(
        storeApp(cubits, home: const Scaffold(body: HistoryScreen())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Statistiques'));
      await tester.pumpAndSettle();

      expect(find.byType(StatisticsScreen), findsOneWidget);
      expect(find.text('Heures les plus actives'), findsOneWidget);
    });
  });
}
