import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constant/routes.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/persist_data.dart';
import '../widget/splash_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const Duration duration = Duration(seconds: 4);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  /// Whether a remembered session is saved; read while the logo shows.
  late final Future<bool> _signedIn;

  @override
  void initState() {
    super.initState();
    _signedIn = _restoreSession();
    _timer = Timer(SplashScreen.duration, _goNext);
  }

  static Future<bool> _restoreSession() async {
    try {
      return await PersistData.restoreSession();
    } catch (e) {
      debugPrint('Reading the saved session failed: $e');
      return false;
    }
  }

  Future<void> _goNext() async {
    final signedIn = await _signedIn;
    // Skip if another screen is already on top (e.g. app opened with --es route /login).
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    // Replace the splash so the back button doesn't return to it.
    Navigator.pushReplacementNamed(
      context,
      signedIn ? Routes.home : Routes.login,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Blue status and navigation bars with white icons, like the design.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.primary,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: const Scaffold(
        backgroundColor: AppColors.primary,
        body: Center(child: SplashLogo()),
      ),
    );
  }
}
