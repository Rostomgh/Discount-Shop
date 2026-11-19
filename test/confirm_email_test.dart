import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/confirm_email/widget/otp_input.dart';
import 'package:discount_shop/shared/utils/localization/app_ localization.dart';
import 'package:discount_shop/shared/utils/persist_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_api.dart';
import 'helpers/test_app.dart';

/// The screen as opened after registering amina@example.com, whose code
/// has the id c-1.
Widget _screen() => testApp(
  Routes.confirmEmail,
  arguments: (email: 'amina@example.com', challengeId: 'c-1'),
);

Widget _otpOnly(OtpInput input) {
  return ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (_, _) => MaterialApp(
      locale: const Locale('fr'),
      supportedLocales: AppLocalizationSetup.supportedLocales,
      localizationsDelegates: AppLocalizationSetup.localizationsDelegates,
      home: Scaffold(body: input),
    ),
  );
}

Future<void> _typeCodeAndConfirm(WidgetTester tester, String code) async {
  await tester.enterText(find.byType(TextField), code);
  await tester.pumpAndSettle();
  await tester.tap(find.text('CONFIRMER'));
  await tester.pumpAndSettle();
}

void main() {
  late FakeAuthApi api;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    api = useFakeAuthApi();
    useDesignScreen();
  });

  testWidgets('shows the translated texts and the email', (tester) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_screen());
    await tester.pumpAndSettle();

    expect(find.text("Confirmer l'e-mail"), findsOneWidget);
    expect(find.textContaining('Renvoyer dans'), findsOneWidget);
    expect(
      find.textContaining('amina@example.com', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('shows the confirm button only once the 6 digits are typed', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_screen());
    await tester.pumpAndSettle();
    expect(find.text('CONFIRMER'), findsNothing);

    await tester.enterText(find.byType(TextField), '12345');
    await tester.pumpAndSettle();
    expect(find.text('CONFIRMER'), findsNothing);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(find.text('CONFIRMER'), findsOneWidget);

    // Deleting a digit hides it again.
    await tester.enterText(find.byType(TextField), '12345');
    await tester.pumpAndSettle();
    expect(find.text('CONFIRMER'), findsNothing);
  });

  testWidgets('the right code signs in and opens the app', (tester) async {
    addTearDown(tester.view.reset);
    api.answers['verify'] = apiResponse(200, {
      'token': '1|abc',
      'token_type': 'Bearer',
    });
    await tester.pumpWidget(_screen());
    await tester.pumpAndSettle();

    await _typeCodeAndConfirm(tester, '123456');

    final sent = api.sent('verify')! as Map<String, dynamic>;
    expect(sent['challenge_id'], 'c-1');
    expect(sent['code'], '123456');
    expect(find.text('home'), findsOneWidget);
    expect(find.text('Votre e-mail est confirmé'), findsOneWidget);
    expect(await PersistData.getAccessToken(), '1|abc');
    await waitForToasts(tester);
  });

  testWidgets('a wrong code shows the server message and clears the boxes', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    api.answers['verify'] = validationError({
      'code': 'Le code est invalide ou a expiré.',
    });
    await tester.pumpWidget(_screen());
    await tester.pumpAndSettle();

    await _typeCodeAndConfirm(tester, '123456');

    expect(find.text('Le code est invalide ou a expiré.'), findsOneWidget);
    expect(find.text('CONFIRMER'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(await PersistData.getAccessToken(), isNull);
    await waitForToasts(tester);
  });

  testWidgets('a network failure keeps the code to try again', (tester) async {
    addTearDown(tester.view.reset);
    api.answers['verify'] = noConnection();
    await tester.pumpWidget(_screen());
    await tester.pumpAndSettle();

    await _typeCodeAndConfirm(tester, '123456');

    expect(
      find.text(
        'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
      ),
      findsOneWidget,
    );
    expect(find.text('CONFIRMER'), findsOneWidget);
    await waitForToasts(tester);
  });

  testWidgets('resend waits 60 s, then sends a new code used next', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    api.answers['registrationCode'] = apiResponse(200, {
      'challenge_id': 'c-2',
      'message': 'If signup verification is pending, a code will be sent.',
    });
    await tester.pumpWidget(_screen());
    await tester.pumpAndSettle();

    // Not yet.
    await tester.tap(find.textContaining('Renvoyer dans'));
    await tester.pump();
    expect(api.calls, isEmpty);

    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renvoyer'));
    await tester.pumpAndSettle();

    expect(api.sent('registrationCode'), 'amina@example.com');
    expect(find.text('Un nouveau code a été envoyé'), findsOneWidget);
    // The countdown starts again.
    expect(find.textContaining('Renvoyer dans'), findsOneWidget);
    await waitForToasts(tester);

    // The next check uses the new code.
    api.answers['verify'] = apiResponse(200, {'token': '1|abc'});
    await _typeCodeAndConfirm(tester, '654321');
    expect((api.sent('verify')! as Map)['challenge_id'], 'c-2');
    await waitForToasts(tester);
  });

  testWidgets('a refused resend shows a toast', (tester) async {
    addTearDown(tester.view.reset);
    api.answers['registrationCode'] = apiResponse(429, {
      'message': 'Too Many Attempts.',
    });
    await tester.pumpWidget(_screen());
    await tester.pumpAndSettle();

    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Renvoyer'));
    await tester.pumpAndSettle();

    expect(
      find.text('Trop de tentatives. Patientez une minute puis réessayez.'),
      findsOneWidget,
    );
    await waitForToasts(tester);
  });

  testWidgets('typing 6 digits fills the boxes and reports the code', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    String? completed;
    await tester.pumpWidget(
      _otpOnly(OtpInput(onCompleted: (c) => completed = c)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '12');
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(completed, isNull);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(completed, '123456');
  });

  testWidgets('ignores letters', (tester) async {
    addTearDown(tester.view.reset);
    String? completed;
    await tester.pumpWidget(
      _otpOnly(OtpInput(onCompleted: (c) => completed = c)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'a1b2c3d4e5f6');
    await tester.pump();
    expect(completed, '123456');
  });

  testWidgets('clearing the controller empties the boxes', (tester) async {
    addTearDown(tester.view.reset);
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_otpOnly(OtpInput(controller: controller)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '123');
    await tester.pump();
    expect(find.text('3'), findsOneWidget);

    controller.clear();
    await tester.pump();
    expect(find.text('3'), findsNothing);
  });
}
