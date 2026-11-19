import 'package:discount_shop/core/constant/routes.dart';
import 'package:discount_shop/features/add_product/logic/add_product_cubit.dart';
import 'package:discount_shop/features/add_product/screen/add_product_screen.dart';
import 'package:discount_shop/features/products/model/product_model.dart';
import 'package:discount_shop/shared/utils/errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_api.dart';
import 'helpers/fake_auth_api.dart';
import 'helpers/fake_products_api.dart';
import 'helpers/store_app.dart';
import 'helpers/test_app.dart';

/// What the add product screen returned to the page that opened it.
ProductModel? _result;

/// A page with a button that opens the add product screen, as home does,
/// with [argument] (the product to edit, or a gallery photo's path).
class _Opener extends StatelessWidget {
  const _Opener({this.argument});

  final Object? argument;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TextButton(
        onPressed: () async {
          _result = await Navigator.pushNamed<ProductModel>(
            context,
            Routes.addProduct,
            arguments: argument,
          );
        },
        child: const Text('open'),
      ),
    );
  }
}

/// A picture of a product as the API answers it.
Map<String, dynamic> _image(int id) => {
  'id': id,
  'url': 'http://localhost:8000/storage/$id/photo.jpg',
  'thumbnail_url': 'http://localhost:8000/storage/$id/conversions/thumb.jpg',
};

void main() {
  late FakeApis apis;

  // rootBundle caches loaded files; a load cached by an earlier test never
  // completes in the next one, so the translations would never load.
  setUp(rootBundle.clear);

  // The device has no camera.
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/camera'),
          (_) async => <Object>[],
        );
  });

  setUp(() {
    _result = null;
    FlutterSecureStorage.setMockInitialValues({});
    apis = useFakeApis();
    useDesignScreen();
  });

  group('AddProductCubit', () {
    const input = ProductInputModel(
      name: 'Écharpe en laine',
      priceMinor: 250000,
      categoryId: 2,
    );

    test(
      'a gallery photo is sent after the product, then it reloads',
      () async {
        apis.productsApi.answers
          ..['createProduct'] = dataResponse(
            productJson(id: 10, name: 'Écharpe en laine', status: 'pending'),
            status: 201,
          )
          ..['uploadImage'] = dataResponse(_image(5), status: 201)
          ..['product'] = dataResponse(
            productJson(id: 10, images: [_image(5)], version: 2),
          );
        final cubit = AddProductCubit(
          apis.products,
          imagePath: '/photos/scarf.jpg',
        );

        final (:product, :photoError) = await cubit.save(input);

        expect(apis.productsApi.sent('createProduct'), {
          'name': 'Écharpe en laine',
          'description': null,
          'price_minor': 250000,
          'category_id': 2,
          'tags': <String>[],
        });
        expect(apis.productsApi.sent('uploadImage'), (
          id: 10,
          path: '/photos/scarf.jpg',
        ));
        expect(photoError, isNull);
        expect(product.images.single.id, 5);
        expect(product.version, 2);
        expect(cubit.state.saving, isFalse);
      },
    );

    test('a new photo replaces the old ones of an edited product', () async {
      final edited = ProductModel.fromJson(
        productJson(id: 2, images: [_image(3)], version: 3),
      );
      apis.productsApi.answers
        ..['updateProduct'] = dataResponse(
          productJson(id: 2, images: [_image(3)], version: 4),
        )
        ..['uploadImage'] = dataResponse(_image(6), status: 201)
        ..['deleteImage'] = apiResponse(200, {'message': 'Supprimée.'})
        ..['product'] = dataResponse(
          productJson(id: 2, images: [_image(6)], version: 6),
        );
      final cubit = AddProductCubit(apis.products, product: edited)
        ..setImage('/photos/new.jpg');

      final (:product, :photoError) = await cubit.save(input);

      final sent =
          apis.productsApi.sent('updateProduct')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.id, 2);
      expect(sent.data['version'], 3);
      expect(apis.productsApi.sent('deleteImage'), (id: 2, media: 3));
      expect(photoError, isNull);
      expect(product.images.single.id, 6);
    });

    test('a photo the API refuses leaves the product saved', () async {
      apis.productsApi.answers
        ..['createProduct'] = dataResponse(
          productJson(id: 10, status: 'pending'),
          status: 201,
        )
        ..['uploadImage'] = validationError({
          'image': "L'image ne doit pas dépasser 2048 pixels.",
        })
        ..['product'] = dataResponse(productJson(id: 10, status: 'pending'));
      final cubit = AddProductCubit(apis.products, imagePath: '/big.jpg');

      final (:product, :photoError) = await cubit.save(input);

      expect(product.id, 10);
      expect((photoError! as ApiException).type, ApiErrorType.validation);
      // A new try edits the saved product instead of adding it again.
      expect(cubit.product?.id, 10);
    });

    test('a product changed elsewhere is reloaded for the next try', () async {
      final edited = ProductModel.fromJson(productJson(id: 2, version: 3));
      apis.productsApi.answers
        ..['updateProduct'] = apiResponse(409, {
          'message': 'Ce produit a été modifié entre-temps.',
        })
        ..['product'] = dataResponse(productJson(id: 2, version: 5));
      final cubit = AddProductCubit(apis.products, product: edited);

      await expectLater(cubit.save(input), throwsA(isA<ApiException>()));

      expect(cubit.product?.version, 5);
      expect(cubit.state.saving, isFalse);
    });

    test('tags ignore case and can be removed', () {
      final cubit = AddProductCubit(apis.products)
        ..toggleTag('Nouveauté')
        ..toggleTag(' laine ');
      expect(cubit.state.tags, ['Nouveauté', 'laine']);
      expect(cubit.hasTag('LAINE'), isTrue);

      cubit.toggleTag('NOUVEAUTÉ');
      expect(cubit.state.tags, ['laine']);
    });
  });

  group('screen', () {
    Future<void> open(WidgetTester tester, {Object? argument}) async {
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        storeApp(AppCubits(apis), home: _Opener(argument: argument)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> tapVisible(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('without a camera it suggests the gallery', (tester) async {
      await open(tester);

      expect(find.text('AJOUT RAPIDE'), findsOneWidget);
      expect(find.textContaining("n'est pas disponible"), findsOneWidget);
    });

    testWidgets('shows what is missing', (tester) async {
      await open(tester);

      await tapVisible(tester, find.text('AJOUTER LE PRODUIT'));

      // The name and the price.
      expect(find.text('Obligatoire'), findsNWidgets(2));
      expect(apis.productsApi.count('createProduct'), 0);
      expect(_result, isNull);
      await waitForToasts(tester);
    });

    testWidgets('sends the new product and returns it', (tester) async {
      apis.productsApi.answers['createProduct'] = dataResponse(
        productJson(
          id: 10,
          name: 'Écharpe en laine',
          priceMinor: 250000,
          categoryId: 2,
          tags: ['Nouveauté'],
          status: 'pending',
        ),
        status: 201,
      );
      await open(tester);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Écharpe en laine');
      await tester.enterText(fields.at(1), '2500');
      await tapVisible(tester, find.text('Choisissez une catégorie'));
      await tester.tap(find.text('Accessoires'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Nouveauté'));
      await tapVisible(tester, find.text('AJOUTER LE PRODUIT'));

      expect(apis.productsApi.sent('createProduct'), {
        'name': 'Écharpe en laine',
        'description': null,
        'price_minor': 250000,
        'category_id': 2,
        'tags': ['Nouveauté'],
      });
      expect(_result?.id, 10);
      expect(find.byType(AddProductScreen), findsNothing);
      expect(
        find.text('Produit envoyé : notre équipe va bientôt le vérifier'),
        findsOneWidget,
      );
      await waitForToasts(tester);
    });

    testWidgets('server errors go under their field', (tester) async {
      apis.productsApi.answers['createProduct'] = validationError({
        'name': 'Ce nom est déjà utilisé.',
      });
      await open(tester);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Souris sans fil');
      await tester.enterText(fields.at(1), '3500');
      await tapVisible(tester, find.text('AJOUTER LE PRODUIT'));

      // Under the field and in the toast.
      expect(find.text('Ce nom est déjà utilisé.'), findsNWidgets(2));
      expect(find.byType(AddProductScreen), findsOneWidget);
      await waitForToasts(tester);

      await tester.enterText(fields.at(0), 'Souris gamer');
      await tester.pumpAndSettle();
      expect(find.text('Ce nom est déjà utilisé.'), findsNothing);
    });

    testWidgets('editing shows the product and sends its version', (
      tester,
    ) async {
      apis.productsApi.answers['updateProduct'] = dataResponse(
        productJson(id: 2, name: 'Souris sans fil', priceMinor: 320000),
      );
      await open(
        tester,
        argument: ProductModel.fromJson(
          productJson(
            id: 2,
            name: 'Souris sans fil',
            priceMinor: 350000,
            version: 3,
          ),
        ),
      );

      final fields = find.byType(TextFormField);
      expect(
        tester.widget<TextFormField>(fields.at(0)).controller!.text,
        'Souris sans fil',
      );
      expect(
        tester.widget<TextFormField>(fields.at(1)).controller!.text,
        '3500',
      );
      // Its category is named once the list is loaded.
      expect(find.text('Informatique'), findsOneWidget);

      await tester.enterText(fields.at(1), '3200');
      await tapVisible(tester, find.text('ENREGISTRER'));

      final sent =
          apis.productsApi.sent('updateProduct')!
              as ({int id, Map<String, dynamic> data});
      expect(sent.id, 2);
      expect(sent.data['price_minor'], 320000);
      expect(sent.data['version'], 3);
      expect(sent.data['category_id'], 1);
      expect(_result?.priceMinor, 320000);
      expect(find.text('Produit enregistré'), findsOneWidget);
      await waitForToasts(tester);
    });
  });
}
