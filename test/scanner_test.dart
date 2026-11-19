import 'package:discount_shop/features/history/logic/history_cubit.dart';
import 'package:discount_shop/features/member_validation/screen/member_validation_screen.dart';
import 'package:discount_shop/features/scanner/logic/scanner_cubit.dart';
import 'package:discount_shop/features/scanner/screen/scanner_screen.dart';
import 'package:discount_shop/features/scanner/widget/scanner_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_history_api.dart';
import 'helpers/fake_member_validation_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

// The camera spinner never stops in tests (there is no scanner plugin), so
// pumpAndSettle would time out.
Future<void> _settle(WidgetTester tester, {int steps = 10}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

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

  group('ScannerCubit', () {
    test('cardCode finds the 20 digits of a member card', () {
      expect(ScannerCubit.cardCode(cardCode), cardCode);
      expect(ScannerCubit.cardCode(' 0942 8133 9901 1234 5678 '), cardCode);
      expect(ScannerCubit.cardCode('0942-8133-9901-1234-5678'), cardCode);
      expect(
        ScannerCubit.cardCode('https://discount.dz/card/$cardCode?v=2'),
        cardCode,
      );
    });

    test('cardCode refuses anything else', () {
      // The card number alone, without its code of the moment.
      expect(ScannerCubit.cardCode('094281339901'), isNull);
      expect(ScannerCubit.cardCode('${cardCode}9'), isNull);
      expect(ScannerCubit.cardCode('dddddddddddddddddddd'), isNull);
      expect(ScannerCubit.cardCode('https://example.com'), isNull);
      expect(ScannerCubit.cardCode('  '), isNull);
    });

    test('a found card is kept until scanAgain', () {
      final cubit = ScannerCubit();
      expect(cubit.cardFound(cardCode), isTrue);
      expect(cubit.state, const ScannerState.found(code: cardCode));
      expect((cubit.state as ScannerFound).scanned, isTrue);

      // The camera keeps sending codes while the card is shown.
      expect(cubit.cardFound('11112222333344445555'), isTrue);
      expect(cubit.state, const ScannerState.found(code: cardCode));

      cubit.scanAgain();
      expect(cubit.state, const ScannerState.scanning());
    });

    test('a code that is not a card changes nothing', () {
      final cubit = ScannerCubit();
      expect(cubit.cardFound('https://example.com'), isFalse);
      expect(cubit.state, const ScannerState.scanning());
    });

    test('formatCode groups digits by 4', () {
      expect(ScannerCubit.formatCode(cardCode), '0942 8133 9901 1234 5678');
      expect(ScannerCubit.formatCode('12345'), '1234 5');
      expect(ScannerCubit.formatCode('https://a.b'), 'https://a.b');
    });
  });

  group('screen', () {
    Future<AppCubits> open(WidgetTester tester) async {
      addTearDown(tester.view.reset);
      final cubits = AppCubits(apis);
      // NavigationScreen loads the store at start.
      await cubits.profile.load();
      await tester.pumpWidget(
        storeApp(
          cubits,
          home: const Scaffold(body: ScannerScreen(active: true)),
        ),
      );
      await _settle(tester);
      return cubits;
    }

    Future<void> typeCard(WidgetTester tester, String digits) async {
      await tester.tap(find.text('SAISIE MANUELLE'));
      await _settle(tester);
      await tester.enterText(find.byType(TextFormField), digits);
      await tester.pump();
      await tester.tap(find.text('VALIDER'));
    }

    testWidgets('shows the branch and the manual entry button', (tester) async {
      await open(tester);

      expect(find.text('Scanner une carte'), findsOneWidget);
      expect(find.text('Agence: Sidi Bel Abbès - Centre'), findsOneWidget);
      expect(find.byType(ScannerView), findsOneWidget);
      expect(find.text('SAISIE MANUELLE'), findsOneWidget);
    });

    testWidgets('manual entry needs the 20 digits', (tester) async {
      final cubits = await open(tester);

      await typeCard(tester, '094281339901');
      await _settle(tester);

      expect(find.text('Saisir le code de la carte'), findsOneWidget);
      expect(
        find.text('Saisissez les 20 chiffres du code de la carte'),
        findsOneWidget,
      );
      expect(cubits.scanner.state, const ScannerState.scanning());
    });

    testWidgets('a typed card opens the member; the discount goes to the '
        'history', (tester) async {
      apis.memberApi.answers['redeem'] = dataResponse(
        redemptionJson(
          id: '9d4c1f6e-0009-4000-8000-000000000009',
          createdAt: DateTime.now(),
        ),
        status: 201,
      );
      final cubits = await open(tester);
      await cubits.history.load();

      await tester.tap(find.text('SAISIE MANUELLE'));
      await _settle(tester);
      await tester.enterText(find.byType(TextFormField), cardCode);
      await tester.pump();
      // Grouped like on the member's screen while typing.
      expect(find.text('0942 8133 9901 1234 5678'), findsOneWidget);
      await tester.tap(find.text('VALIDER'));
      // The green frame, the page transition, then the member loads.
      await _settle(tester, steps: 25);

      expect(
        cubits.scanner.state,
        const ScannerState.found(code: cardCode, scanned: false),
      );
      expect(
        (apis.memberApi.sent('verifyCard')!
                as ({int branchId, String cardCode}))
            .cardCode,
        cardCode,
      );
      expect(find.text('Soundous Bel'), findsOneWidget);
      expect(find.text('Code de la carte saisi manuellement'), findsOneWidget);

      await tester.tap(find.text('Rentrée scolaire'));
      await _settle(tester);
      await tester.enterText(find.byType(TextFormField).first, '2500');
      await tester.pump();
      await tester.tap(find.text('APPLIQUER LA PROMOTION'));
      await _settle(tester);
      await tester.tap(find.text('TERMINÉ'));
      await _settle(tester);

      expect(find.byType(MemberValidationScreen), findsNothing);
      expect(cubits.scanner.state, const ScannerState.scanning());
      final history = cubits.history.state as HistoryLoaded;
      expect(history.redemptions.first.id, endsWith('0009'));
      expect(history.total, 3);
    });

    testWidgets('a scanned code that is not a card is said once', (
      tester,
    ) async {
      final cubits = await open(tester);
      final view = tester.widget<ScannerView>(find.byType(ScannerView));

      // The camera sees the same code many times a second.
      view.onDetect('https://example.com');
      view.onDetect('https://example.com');
      await tester.pump();
      await _settle(tester, steps: 3);

      expect(
        find.text("Ce code n'est pas une carte de membre"),
        findsOneWidget,
      );
      expect(cubits.scanner.state, const ScannerState.scanning());

      // A real card is opened at once.
      view.onDetect(cardCode);
      await _settle(tester, steps: 25);
      expect(find.text('Identité vérifiée via QR'), findsOneWidget);
      await _settle(tester, steps: 50);
    });

    testWidgets('a partner who cannot check cards is told so', (tester) async {
      apis.profileApi.answers['storeContext'] = storeContextResponse(
        owner: false,
        permissions: ['view_history'],
      );
      await open(tester);

      expect(
        find.text(
          'Votre compte ne peut pas vérifier les cartes de membre dans ce '
          'magasin',
        ),
        findsOneWidget,
      );
      expect(find.byType(ScannerView), findsNothing);
      expect(find.text('SAISIE MANUELLE'), findsNothing);
    });

    testWidgets('a store without an active branch is asked for one', (
      tester,
    ) async {
      apis.profileApi.answers['branches'] = branchesResponse([
        branchJson(active: false),
      ]);
      await open(tester);

      expect(
        find.text(
          'Votre magasin doit avoir une agence active pour vérifier les cartes',
        ),
        findsOneWidget,
      );
      expect(find.text('Ajouter une agence'), findsOneWidget);
      expect(find.byType(ScannerView), findsNothing);
    });
  });
}
