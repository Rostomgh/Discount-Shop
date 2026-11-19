import 'package:discount_shop/core/extensions/price.dart';
import 'package:discount_shop/features/discounts/model/discount_model.dart';
import 'package:discount_shop/features/home/logic/home_cubit.dart';
import 'package:discount_shop/features/home/widget/products_section.dart';
import 'package:discount_shop/features/products/model/product_model.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_auth_api.dart';
import 'helpers/fake_discounts_api.dart';
import 'helpers/fake_products_api.dart';
import 'helpers/fake_profile_api.dart';
import 'helpers/store_app.dart';

/// What FakeProductsApi.products keeps of each call.
typedef _ProductsCall = ({int shop, int page, int? categoryId, String? status});

void main() {
  late FakeApis apis;
  late HomeCubit home;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    apis = FakeApis();
    home = HomeCubit(apis.products);
  });

  List<int> shownIds() =>
      (home.state as HomeLoaded).products.map((p) => p.id).toList();

  group('HomeCubit', () {
    test(
      'load shows loading, then the store products and their categories',
      () async {
        final states = expectLater(
          home.stream,
          emitsInOrder([isA<HomeLoading>(), isA<HomeLoaded>()]),
        );
        await home.load();
        await states;

        final loaded = home.state as HomeLoaded;
        expect(loaded.products.map((p) => p.name), [
          'Clavier mécanique RGB',
          'Souris sans fil',
          'Sac à dos 25 L',
        ]);
        expect(loaded.products.last.status, 'pending');
        expect(loaded.total, 3);
        expect(loaded.hasMore, isFalse);
        // The categories the products use, by name, name the chips.
        expect(loaded.categories.map((c) => c.name), [
          'Accessoires',
          'Informatique',
        ]);
        final sent = apis.productsApi.sent('products')! as _ProductsCall;
        expect((sent.shop, sent.page, sent.categoryId), (1, 1, null));
      },
    );

    test('a failed load keeps the reason', () async {
      apis.productsApi.answers['products'] = noConnection();
      await home.load();

      final error = (home.state as HomeError).error as ApiException;
      expect(error.type, ApiErrorType.noConnection);
    });

    test('a partner without a store gets noStore', () async {
      apis.profileApi.answers['storeContext'] = noStoreResponse();
      await home.load();

      final error = (home.state as HomeError).error as ApiException;
      expect(error.type, ApiErrorType.noStore);
      expect(apis.productsApi.count('products'), 0);
    });

    test('selectCategory loads the products of that category', () async {
      await home.load();
      apis.productsApi.answers['products'] = productsResponse([
        productJson(id: 3, name: 'Sac à dos 25 L', categoryId: 2),
      ]);

      await home.selectCategory(2);

      final loaded = home.state as HomeLoaded;
      expect(loaded.categoryId, 2);
      expect(shownIds(), [3]);
      expect(loaded.total, 1);
      // The other chips stay, to go back.
      expect(loaded.categories.map((c) => c.id), containsAll([1, 2]));
      expect(
        (apis.productsApi.sent('products')! as _ProductsCall).categoryId,
        2,
      );
    });

    test('a failed filter goes back to the list shown', () async {
      await home.load();
      apis.productsApi.answers['products'] = noConnection();

      await expectLater(home.selectCategory(2), throwsA(isA<ApiException>()));

      final loaded = home.state as HomeLoaded;
      expect(loaded.categoryId, isNull);
      expect(loaded.filtering, isFalse);
      expect(shownIds(), [1, 2, 3]);
    });

    test('loadMore adds the next page', () async {
      apis.productsApi.answers['products'] = (Object? sent) =>
          (sent! as _ProductsCall).page == 1
          ? productsResponse(defaultProducts(), 1, 2)
          : productsResponse(
              [
                productJson(
                  id: 4,
                  name: 'Écran 24 pouces',
                  priceMinor: 2900000,
                ),
              ],
              2,
              2,
            );
      await home.load();
      expect((home.state as HomeLoaded).hasMore, isTrue);

      await home.loadMore();

      expect(shownIds(), [1, 2, 3, 4]);
      expect((home.state as HomeLoaded).hasMore, isFalse);
      expect((apis.productsApi.sent('products')! as _ProductsCall).page, 2);
    });

    test('a failed page can be tried again', () async {
      apis.productsApi.answers['products'] = productsResponse(null, 1, 2);
      await home.load();
      apis.productsApi.answers['products'] = noConnection();

      await home.loadMore();

      final loaded = home.state as HomeLoaded;
      expect(loaded.loadMoreFailed, isTrue);
      expect(loaded.loadingMore, isFalse);
      expect(shownIds(), [1, 2, 3]);
    });

    test('addProduct puts the new product first', () async {
      await home.load();

      home.addProduct(
        ProductModel.fromJson(
          productJson(id: 9, name: 'Webcam HD', status: 'pending'),
        ),
      );

      expect(shownIds(), [9, 1, 2, 3]);
      expect((home.state as HomeLoaded).total, 4);
    });

    test('replaceProduct shows the new details', () async {
      await home.load();

      home.replaceProduct(
        ProductModel.fromJson(
          productJson(id: 2, name: 'Souris ergonomique', version: 2),
        ),
      );

      final loaded = home.state as HomeLoaded;
      expect(shownIds(), [1, 2, 3]);
      expect(loaded.products[1].name, 'Souris ergonomique');
    });

    test('archive asks the API, then takes the product off', () async {
      apis.productsApi.answers['archiveProduct'] = dataResponse(
        productJson(id: 2, name: 'Souris sans fil'),
      );
      await home.load();

      await home.archive((home.state as HomeLoaded).products[1]);

      expect(apis.productsApi.sent('archiveProduct'), 2);
      expect(shownIds(), [1, 3]);
      expect((home.state as HomeLoaded).total, 2);
    });

    test('a refused archive keeps the product', () async {
      apis.productsApi.answers['archiveProduct'] = apiResponse(403, {
        'message': 'This action is unauthorized.',
      });
      await home.load();

      await expectLater(
        home.archive((home.state as HomeLoaded).products[1]),
        throwsA(isA<ApiException>()),
      );
      expect(shownIds(), [1, 2, 3]);
    });

    test('the product categories are loaded once', () async {
      await home.load();
      await home.categories();
      await home.categories();
      expect(apis.productsApi.count('categories'), 1);
    });

    test('reset forgets the products', () async {
      await home.load();
      home.reset();
      expect(home.state, const HomeState.initial());
    });
  });

  group('ProductsSection.bestDiscount', () {
    final mouse = ProductModel.fromJson(productJson(id: 2, priceMinor: 350000));

    test('picks the live discount that lowers the price the most', () {
      final discounts = [
        // On the whole bill: not about the mouse.
        DiscountModel.fromJson(offerJson()),
        DiscountModel.fromJson(
          offerJson(id: 2, type: 'special_price', value: 290000, productId: 2),
        ),
        // 25% off: 2 625 DA.
        DiscountModel.fromJson(
          offerJson(
            id: 3,
            type: 'product_percentage',
            value: 2500,
            productId: 2,
          ),
        ),
        // Lower still, but not approved yet.
        DiscountModel.fromJson(
          offerJson(
            id: 4,
            type: 'product_fixed',
            value: 200000,
            productId: 2,
            status: 'pending',
          ),
        ),
      ];

      final best = ProductsSection.bestDiscount(mouse, discounts);

      expect(best?.id, 3);
      expect(best!.unitPriceMinor(mouse.priceMinor), 262500);
    });

    test('a "buy 2, get 1" counts when nothing lowers the price', () {
      final buyGet = DiscountModel.fromJson(
        offerJson(
          id: 5,
          type: 'buy_get',
          value: null,
          productId: 2,
          buyQuantity: 2,
          freeQuantity: 1,
        ),
      );
      final keyboard = ProductModel.fromJson(productJson());

      expect(ProductsSection.bestDiscount(mouse, [buyGet])?.id, 5);
      expect(ProductsSection.bestDiscount(keyboard, [buyGet]), isNull);
    });

    test('a paused or ended discount is left out', () {
      final paused = DiscountModel.fromJson(
        offerJson(
          id: 6,
          type: 'special_price',
          value: 290000,
          productId: 2,
          pausedAt: DateTime.now(),
        ),
      );
      final ended = DiscountModel.fromJson(
        offerJson(
          id: 7,
          type: 'special_price',
          value: 290000,
          productId: 2,
          startsAt: DateTime.now().subtract(const Duration(days: 10)),
          endsAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      expect(ProductsSection.bestDiscount(mouse, [paused, ended]), isNull);
    });
  });

  test('asPrice groups thousands', () {
    // Drop the direction marks and use normal spaces to compare.
    String plain(String s) => s
        .replaceAll(String.fromCharCode(0x2066), '')
        .replaceAll(String.fromCharCode(0x2069), '')
        .replaceAll(String.fromCharCode(0xA0), ' ');
    expect(plain(3150.4.asPrice), '3 150');
    expect(plain(650.asPrice), '650');
    expect(plain(1234567.asPrice), '1 234 567');
  });
}
