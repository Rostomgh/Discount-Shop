import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/splash/screen/splash_screen.dart';
import 'package:discount_shop/shared/utils/persist_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

Widget _app() {
  return ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (_, _) => MaterialApp(
      routes: {
        Routes.splash: (_) => const SplashScreen(),
        Routes.login: (_) => const Scaffold(body: Text('login')),
        Routes.home: (_) => const Scaffold(body: Text('home')),
      },
    ),
  );
}

void main() {
  setUp(rootBundle.clear);

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    useDesignScreen();
  });

  testWidgets('goes to the login screen after the splash duration', (
    tester,
  ) async {
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app());

    await tester.pump(
      SplashScreen.duration - const Duration(milliseconds: 100),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('login'), findsNothing);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('login'), findsOneWidget);
  });

  testWidgets('opens the app when a remembered session is saved', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({
      'x-auth-token': '1|abc',
      'remember-me': 'true',
    });

    await tester.pumpWidget(_app());
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('forgets a session that was not remembered', (tester) async {
    addTearDown(tester.view.reset);
    FlutterSecureStorage.setMockInitialValues({
      'x-auth-token': '1|abc',
      'remember-me': 'false',
    });

    await tester.pumpWidget(_app());
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();

    expect(find.text('login'), findsOneWidget);
    expect(await PersistData.getAccessToken(), isNull);
  });
}
