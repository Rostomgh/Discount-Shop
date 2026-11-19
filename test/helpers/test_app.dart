import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/shared/utils/app_router.dart';
import 'package:discount_shop/shared/utils/localization/app_ localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

/// The app's routes in French, starting on [route] without the splash.
/// /home is a plain "home" text: the real one needs the app-wide cubits.
Widget testApp(String route, {Object? arguments}) {
  final router = AppRouter();
  Route<dynamic>? generate(RouteSettings settings) =>
      settings.name == Routes.home
      ? MaterialPageRoute(
          builder: (_) => const Scaffold(body: Text('home')),
          settings: settings,
        )
      : router.onGenerateRoute(settings);

  return ScreenUtilInit(
    designSize: const Size(430, 932),
    builder: (_, _) => ToastificationWrapper(
      child: MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: AppLocalizationSetup.supportedLocales,
        localizationsDelegates: AppLocalizationSetup.localizationsDelegates,
        onGenerateRoute: generate,
        onUnknownRoute: router.onUnknownRoute,
        onGenerateInitialRoutes: (_) => [
          generate(RouteSettings(name: route, arguments: arguments))!,
        ],
      ),
    ),
  );
}

/// Lets the toasts close, so no timer is left when the test ends.
Future<void> waitForToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

/// Uses a 430 x 932 screen, like the design.
void useDesignScreen() {
  final view =
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
  view.physicalSize = const Size(430, 932);
  view.devicePixelRatio = 1;
}
