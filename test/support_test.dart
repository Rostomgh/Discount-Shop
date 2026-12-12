import 'package:discount_shop/core/constant/enums.dart';
import 'package:discount_shop/features/profile/screen/profile_screen.dart';
import 'package:discount_shop/features/support/logic/new_support_request_cubit.dart';
import 'package:discount_shop/features/support/logic/support_cubit.dart';
import 'package:discount_shop/features/support/model/support_request_model.dart';
import 'package:discount_shop/features/support/screen/new_support_request_screen.dart';
import 'package:discount_shop/features/support/screen/support_screen.dart';
import 'package:discount_shop/shared/widgets/field_label.dart';
import 'package:discount_shop/shared/widgets/labeled_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_auth_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/fake_support_api.dart';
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

/// The support page, opened from the profile tab's Help section.
Future<void> _openSupport(WidgetTester tester, FakeApis apis) async {
  await _openProfile(tester, apis);
  await tester.scrollUntilVisible(find.text('Contacter le support'), 200);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Contacter le support'));
  await tester.pumpAndSettle();
  expect(find.byType(SupportScreen), findsOneWidget);
}

/// The form of a new message, opened from the support page.
Future<void> _openForm(WidgetTester tester, FakeApis apis) async {
  await _openSupport(tester, apis);
  await tester.tap(find.text('NOUVEAU MESSAGE'));
  await tester.pumpAndSettle();
  expect(find.byType(NewSupportRequestScreen), findsOneWidget);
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

Future<void> _fill(WidgetTester tester) async {
  await tester.enterText(_field('Sujet *'), ' Logo refusé ');
  await tester.enterText(
    _field('Message *'),
    'Le logo PNG de 1 Mo est refusé.',
  );
  await tester.pumpAndSettle();
}

Future<void> _send(WidgetTester tester) async {
  await tester.tap(find.text('ENVOYER'));
  await tester.pumpAndSettle();
}

// The account's messages to the support team and their replies (with or
// without a store).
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

  group('cubits', () {
    test(
      'SupportCubit loads the messages, then more, and adds a sent one',
      () async {
        apis.supportApi.answers['requests'] = (Object? page) => page == 1
            ? pageResponse(defaultSupportRequests(), totalPages: 2, total: 3)
            : pageResponse(
                [supportRequestJson(id: 0, topic: 'Ancien message')],
                page: 2,
                totalPages: 2,
                total: 3,
              );
        final cubit = SupportCubit(apis.support);

        await cubit.load();
        var loaded = cubit.state as SupportLoaded;
        expect(loaded.requests.map((r) => r.topic), [
          'Logo du magasin',
          'Coupon refusé',
        ]);
        final answered = loaded.requests.last;
        expect(answered.status, SupportStatus.resolved);
        expect(answered.reply, startsWith('Le coupon était expiré'));
        expect(loaded.requests.first.status, SupportStatus.open);
        expect(loaded.requests.first.reply, isNull);

        await cubit.loadMore();
        loaded = cubit.state as SupportLoaded;
        expect(loaded.requests.last.topic, 'Ancien message');
        expect(loaded.hasMore, isFalse);

        cubit.sent(
          SupportRequestModel.fromJson(
            supportRequestJson(id: 10, topic: 'Nouveau'),
          ),
        );
        loaded = cubit.state as SupportLoaded;
        expect(loaded.requests.first.topic, 'Nouveau');
        expect(loaded.total, 4);
      },
    );

    test('a message sent again after a lost answer keeps its key', () async {
      final cubit = NewSupportRequestCubit(apis.support);
      const message = SupportRequestInputModel(
        topic: 'Logo refusé',
        message: 'Le logo est refusé.',
      );
      apis.supportApi.answers['send'] = noConnection();

      await cubit.send(message);
      expect(cubit.state, isA<NewSupportRequestFailure>());
      final first = apis.supportApi.sent('send')! as Map<String, dynamic>;
      expect(
        first['idempotency_key'],
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-')),
      );
      expect(first['topic'], 'Logo refusé');
      expect(first['message'], 'Le logo est refusé.');

      apis.supportApi.answers['send'] = dataResponse(
        supportRequestJson(id: 10, topic: 'Logo refusé'),
        status: 201,
      );
      await cubit.send(message);
      final again = apis.supportApi.sent('send')! as Map<String, dynamic>;
      expect(again['idempotency_key'], first['idempotency_key']);
      final sent = cubit.state as NewSupportRequestSent;
      expect(sent.request.id, 10);

      await cubit.send(
        const SupportRequestInputModel(topic: 'Autre', message: 'Autre.'),
      );
      final other = apis.supportApi.sent('send')! as Map<String, dynamic>;
      expect(other['idempotency_key'], isNot(first['idempotency_key']));
    });
  });

  testWidgets('the profile offers the statistics and the support', (
    tester,
  ) async {
    await _openProfile(tester, apis);

    expect(find.text('Statistiques', skipOffstage: false), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Contacter le support'), 200);
    expect(find.text('AIDE'), findsOneWidget);
  });

  testWidgets('a cashier gets the support but not the statistics', (
    tester,
  ) async {
    apis.profileApi.answers['storeContext'] = storeContextResponse(
      owner: false,
      permissions: ['redeem'],
    );
    await _openProfile(tester, apis);

    await tester.scrollUntilVisible(find.text('Contacter le support'), 200);
    expect(find.text('Statistiques', skipOffstage: false), findsNothing);
  });

  testWidgets('lists the messages with where they stand and the replies', (
    tester,
  ) async {
    await _openSupport(tester, apis);

    expect(find.text('Aide et support'), findsOneWidget);
    expect(find.text('Logo du magasin'), findsOneWidget);
    expect(find.text('En attente de réponse'), findsOneWidget);
    expect(find.text('Coupon refusé'), findsOneWidget);
    expect(find.text('Répondu'), findsOneWidget);
    expect(find.text("Réponse de l'équipe"), findsOneWidget);
    expect(
      find.text('Le coupon était expiré ; nous en avons créé un nouveau.'),
      findsOneWidget,
    );
    expect(apis.supportApi.sent('requests'), 1);
  });

  testWidgets('without messages, the page says what it is for', (tester) async {
    apis.supportApi.answers['requests'] = pageResponse([]);
    await _openSupport(tester, apis);

    expect(find.text('Aucun message pour le moment'), findsOneWidget);
  });

  testWidgets('an error can be tried again', (tester) async {
    apis.supportApi.answers['requests'] = noConnection();
    await _openSupport(tester, apis);

    expect(find.text('Impossible de charger vos messages'), findsOneWidget);
    apis.supportApi.answers['requests'] = pageResponse(
      defaultSupportRequests(),
    );
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.text('Logo du magasin'), findsOneWidget);
  });

  testWidgets('a new message is sent and shown first', (tester) async {
    await _openForm(tester, apis);

    await _fill(tester);
    await _send(tester);

    final sent = apis.supportApi.sent('send')! as Map<String, dynamic>;
    expect(sent['topic'], 'Logo refusé');
    expect(sent['message'], 'Le logo PNG de 1 Mo est refusé.');
    expect(sent['idempotency_key'], isA<String>());
    expect(find.byType(SupportScreen), findsOneWidget);
    expect(find.text('Message envoyé'), findsOneWidget);
    expect(find.text('Logo refusé'), findsOneWidget);
    expect(find.text('En attente de réponse'), findsNWidgets(2));
    await waitForToasts(tester);
  });

  testWidgets('the form asks for the subject and the message', (tester) async {
    await _openForm(tester, apis);

    await _send(tester);

    expect(find.text('Obligatoire'), findsNWidgets(2));
    expect(apis.supportApi.count('send'), 0);
    await waitForToasts(tester);
  });

  testWidgets("the server's errors show under their field", (tester) async {
    apis.supportApi.answers['send'] = validationError({
      'topic': 'Le sujet ne doit pas dépasser 150 caractères.',
    });
    await _openForm(tester, apis);

    await _fill(tester);
    await _send(tester);

    expect(find.byType(NewSupportRequestScreen), findsOneWidget);
    expect(
      find.text('Le sujet ne doit pas dépasser 150 caractères.'),
      findsWidgets,
    );
    await waitForToasts(tester);
    await tester.enterText(_field('Sujet *'), 'Logo');
    await tester.pumpAndSettle();
    expect(
      find.text('Le sujet ne doit pas dépasser 150 caractères.'),
      findsNothing,
    );
  });

  testWidgets('a refused message says why and stays on the form', (
    tester,
  ) async {
    apis.supportApi.answers['send'] = apiResponse(429, {
      'message': 'Too Many Attempts.',
    });
    await _openForm(tester, apis);

    await _fill(tester);
    await _send(tester);

    expect(find.byType(NewSupportRequestScreen), findsOneWidget);
    expect(
      find.text('Trop de tentatives. Patientez une minute puis réessayez.'),
      findsOneWidget,
    );
    expect(
      (apis.supportApi.sent('send')! as Map<String, dynamic>)['topic'],
      'Logo refusé',
    );
    await waitForToasts(tester);
  });
}
