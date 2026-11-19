import 'package:flutter/foundation.dart';

class Endpoints {
  /// Root of the API. On a phone, run the app with
  /// `--dart-define=API_BASE_URL=http://<computer IP>:8000/api/v1/`
  /// and start the backend with `php artisan serve --host=0.0.0.0`.
  static String get baseUrl {
    const custom = String.fromEnvironment('API_BASE_URL');
    if (custom.isNotEmpty) return custom;
    // The Android emulator reaches the computer's 127.0.0.1 at 10.0.2.2.
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return 'http://${isAndroid ? '10.0.2.2' : '127.0.0.1'}:8000/api/v1/';
  }

  // Auth
  static const String registerStore = 'auth/register-store';
  static const String verify = 'auth/verify';
  static const String registrationCode = 'auth/registration-code';
  static const String forgotPassword = 'auth/forgot-password';
  static const String login = 'auth/login';
  static const String logout = 'auth/logout';
  static const String me = 'auth/me';

  // Store
  /// The stores the partner owns or works at, with their permissions.
  static const String storeContext = 'store/context';
  static const String businessCategories = 'business-categories';
  static String shop(int id) => 'store/shops/$id';
  static String shopLogo(int id) => 'store/shops/$id/logo';

  // Branches
  static String branches(int shop) => 'store/shops/$shop/branches';
  static String branch(int shop, int branch) =>
      'store/shops/$shop/branches/$branch';

  // Products
  /// The product categories (not the business categories of stores).
  static const String productCategories = 'categories';
  static String products(int shop) => 'store/shops/$shop/products';
  static String product(int shop, int product) =>
      'store/shops/$shop/products/$product';
  static String restoreProduct(int shop, int product) =>
      'store/shops/$shop/products/$product/restore';
  static String productImages(int product) => 'store/products/$product/images';
  static String productImage(int product, int media) =>
      'store/products/$product/images/$media';

  // Offers (the app calls them discounts) and their coupons
  static String offers(int shop) => 'store/shops/$shop/offers';
  static String offer(int shop, int offer) => 'store/shops/$shop/offers/$offer';
  static String offerState(int shop, int offer) =>
      'store/shops/$shop/offers/$offer/state';
  static String coupons(int shop, int offer) =>
      'store/shops/$shop/offers/$offer/coupons';
  static String couponBatches(int shop, int offer) =>
      'store/shops/$shop/offers/$offer/coupon-batches';
  static String couponState(int shop, int offer, int coupon) =>
      'store/shops/$shop/offers/$offer/coupons/$coupon/state';

  // Member cards and redemptions
  static const String verifyCard = 'store/cards/verify';
  static const String redemptions = 'store/redemptions';
  static String cancelRedemption(String id) => 'store/redemptions/$id/cancel';
  static String shopRedemptions(int shop) => 'store/shops/$shop/redemptions';

  /// [url] of an uploaded image, made reachable from this device: the API
  /// builds it from its own APP_URL (http://localhost:8000), which a phone
  /// or the emulator can't reach, so it gets the API's host instead.
  static String mediaUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !const {'localhost', '127.0.0.1'}.contains(uri.host)) {
      return url;
    }
    final api = Uri.parse(baseUrl);
    return uri
        .replace(scheme: api.scheme, host: api.host, port: api.port)
        .toString();
  }

  static const String refresh = 'auth/refresh';

  /// Calls made before signing in: they never carry the saved token.
  static const Set<String> public = {
    registerStore,
    verify,
    registrationCode,
    forgotPassword,
    login,
    refresh,
  };
}
