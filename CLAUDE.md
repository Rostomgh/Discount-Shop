# Discount Shop

Flutter app (Dart ^3.9) in English, Arabic and French.

## Folder structure

```
lib/
├── main.dart              # app setup; app-wide cubits/blocs are registered in MultiBlocProvider here
├── core/
│   ├── constant/          # AppConstants, Endpoints, AppImages, Routes, strings, enums
│   │   └── theme/         # AppColors, AppTheme
│   └── extensions/        # bidi.dart (`ltrIsolated`), price.dart (`asPrice`)
├── logic/                 # app-wide cubits/blocs used by many features (e.g. lang_cubit)
├── shared/
│   ├── utils/             # DioHelper, PersistData, AppRouter, DepInj, NotificationServices, localization,
│   │                      # functions.dart (pickGalleryImage, showToast, showErrorToast),
│   │                      # errors.dart (ApiException, sendRequest), validators.dart (Validators, normalizePhone)
│   └── widgets/           # widgets used by several features (GradientButton, AppTextField,
│                          # LabeledTextField, PasswordField, FieldLabel, LanguageMenuButton, GridBackground,
│                          # TopGlow, FadeSlideIn, StatusMessage, Pulsing, CameraCircleButton, CameraMessage,
│                          # DiscountSelector, PageHeader, ConfirmDialog)
└── features/
    └── <feature>/
        ├── logic/         # cubit or bloc + its state
        ├── model/         # api, repository, response models
        ├── screen/        # the feature's full pages
        └── widget/        # components used by the screens
assets/
├── images/                # logo.svg, ... (bundled in the app)
├── lang/                  # en.json, ar.json, fr.json
└── native_splash/         # used only by flutter_native_splash, not bundled
```

## Feature rules

Every feature is one folder in `lib/features/` with exactly these four subfolders.
Do not create other folders inside a feature (no `domain`, `presentation`, `data`, or `screen/widget`).

| Folder    | Contains | File names |
|-----------|----------|------------|
| `logic/`  | Cubit or Bloc and its state (freezed) | `<name>_cubit.dart` + `<name>_state.dart` (part file), or `<name>_bloc.dart` + `_event.dart` + `_state.dart` |
| `model/`  | API calls, repository, response models | `<name>_api.dart`, `<name>_repository.dart`, `<name>_model.dart` |
| `screen/` | The feature's full pages only | `<name>_screen.dart` |
| `widget/` | Components the screens are built from, one per file | `<component_name>.dart` |

- Screens stay short: they put widgets together, and the UI pieces live in `widget/`.
- A widget needed by a second feature moves to `lib/shared/widgets/`; features don't import each other's widgets.
- Empty folders keep a `.gitkeep` so git tracks them; delete it when adding the first real file.

Current features: `auth` (model only: `AuthApi` and `AuthRepository` for every account call, used by the
login, register and confirm_email cubits), `login` (route `/login`: email + password, "Remember me", `LoginCubit`),
`register` (route `/register`: creates the account, `RegisterCubit`),
`confirm_email` (route `/confirm-email`, argument `(email: ..., challengeId: ...)`: the 6-digit code the
API emailed, `ConfirmEmailCubit`),
`become_partner` (UI only, route `/become-partner`: the business application form, not opened yet; see Auth),
`navigation` (route `/home`: the bottom nav bar and its tabs, selected tab in `NavigationCubit`),
`home` (the first tab: the partner's discounted products, `HomeCubit`; fake data in `HomeRepository`),
`add_product` (route `/add-product`: camera or gallery photo + product form),
`history` (the second tab: transactions with search, swipe to delete + undo, delete all; `HistoryCubit`,
fake data in `HistoryRepository`), `scanner` (the third tab: scan a member's QR card or type its
12-digit number, `ScannerCubit`), `profile` (the fourth tab: the store, settings and log out,
`ProfileCubit`; fake data in `ProfileRepository`; routes `/store-information` and `/change-branch`),
`discounts` (routes `/add-discount` and `/manage-discounts`: the discounts the partner gives to members,
`DiscountsCubit`; fake data in `DiscountsRepository`), `member_validation` (route `/member-validation`: the member of a
scanned card and the offer to apply, `MemberValidationCubit`; fake data in `MemberValidationRepository`),
`splash`.

Flow: splash → `/home` when a remembered session is saved, else login. Login → home. The login's
"Become a Partner" link → register → confirm_email → home. Screens that open home use
`pushNamedAndRemoveUntil`, so back doesn't return to the forms.

## Auth (API)

- Backend: the Laravel `discount-api` project (`php artisan serve --host=127.0.0.1 --port=8000`, docs at
  `http://127.0.0.1:8000/docs/api`). `Endpoints.baseUrl` is `http://10.0.2.2:8000/api/v1/` on the
  Android emulator (its way to the computer's 127.0.0.1) and `http://127.0.0.1:8000/api/v1/` elsewhere.
  On a phone: `flutter run --dart-define=API_BASE_URL=http://<computer IP>:8000/api/v1/` and serve
  with `--host=0.0.0.0`.
- Register: `POST auth/register-store` (first_name, last_name, phone, email, password,
  password_confirmation, locale) returns a `challenge_id`; the API emails a 6-digit code (locally
  in Mailpit, `http://127.0.0.1:8026`). `POST auth/verify` with the code returns the token; until then
  login answers "Invalid credentials". `POST auth/registration-code` sends a new code (the confirm
  screen allows it every 60 s). Register replaces itself with confirm_email, because the account
  exists once it's sent.
- Login: `POST auth/login` (email, password, device_name) returns a Sanctum token (30 days, no refresh
  call: `AuthRepository.refreshToken` is never used). `PersistData.saveSession` stores it; without
  "Remember me" `PersistData.restoreSession` forgets it at the next start. Log out clears it and
  revokes it on the server in the background (`AuthRepository.logout`).
- Errors: `sendRequest` (`errors.dart`) turns any non-2xx answer or network failure into an
  `ApiException` (type + the server's field errors); cubits emit it in their failure state and
  screens show it with `showErrorToast`. DioHelper sends `Accept-Language` (the app language, set by
  `LangCubit`), so the server's validation messages are already translated and shown as they are;
  technical ones (5xx, timeouts, 429...) use the app's `error_*` texts. Forms check the API's rules
  first (`Validators`) and show the server's field errors under the matching field until it's edited.
- After the email is confirmed, the API expects the store onboarding (`GET store/onboarding`): "Open
  my own store" submits `POST store/applications` (company_name, business_category_id, branch_count,
  address, terms_accepted), which is what the become_partner form is for. Not built yet.
- Known gap: an account that leaves before confirming its email can't log in, and registering again
  says it already exists; the app has no way yet to ask for a new code from the login.
- "Forgot password?" and "Continue with Google" show "coming soon" (the API has forgot-password, not Google).

Nav bar tabs are the `NavTab` enum (`core/constant/enums.dart`): home, history, scanner, profile.
`NavigationScreen` keeps them in an `IndexedStack` (in `NavTab` order) so tabs keep their state.
A tab is built the first time it's opened, so it loads its data and plays its entrance animation
when the partner sees it.
`ScannerScreen` gets `active` (its tab is selected): the camera only runs while the tab is shown and
the app is in the foreground, since `IndexedStack` keeps the tab alive.
Switch tabs from anywhere with `context.read<NavigationCubit>().selectTab(NavTab.x)`.

Profile tab: the store header, Account (store information, change branch), Discounts (add, manage),
App settings (language switch for en/fr/ar, appearance) and log out. `ProfileCubit` and `DiscountsCubit`
are app-wide (in `main.dart`) so the pages they open share their data with the tab; the store pages
open only once the store is loaded. Log out asks first, opens `/login`, then resets `ProfileCubit`,
`DiscountsCubit` and the selected tab (home and history data are not reset).
The app version under the button comes from `package_info_plus` (the version in `pubspec.yaml`).

Adding a product: the home "Add a product" button opens `AddProductOptions` (camera or gallery).
Gallery picks the photo first and passes its path as the `/add-product` route argument; camera opens
`/add-product` with the live camera. The screen pops with a `ProductModel`, which home adds to
`HomeCubit` (new products are in memory only). `AddProductCubit` is created in `AppRouter` for that
route, not in `main.dart`, so every visit starts with an empty form; do the same for other cubits
that belong to one screen visit.

## Adding a new feature

1. Create `lib/features/<feature>/{logic,model,screen,widget}`.
2. Add endpoints to `lib/core/constant/endpointes.dart`.
3. `model/`: `<feature>_api.dart` (uses `DioHelper`), `<feature>_repository.dart`, response models with `fromJson`.
4. `logic/`: cubit + freezed state (`sealed class`), then run build_runner.
5. `widget/` components, then `screen/` pages.
6. Add the route to `Routes` (`core/constant/routes.dart`) and `AppRouter.onGenerateRoute`.
7. Register the cubit in `MultiBlocProvider` in `main.dart` (or in the route, if it's per visit).
8. Add every new text key to all three files in `assets/lang/`.

## Conventions

- Sizes use flutter_screenutil (`.w`, `.h`, `.sp`); design size is 430×932.
  Android can draw the first frame before the screen has a size, so every ScreenUtil value is 0
  for that frame: never loop with a ScreenUtil value as the step without guarding against 0
  (this froze the app once, in the login grid painter).
- Texts inside a `Row` get `Flexible` + `TextOverflow.ellipsis` so long translations don't overflow.
- Numbers, prices, percentages, phone numbers or codes inside Arabic text: wrap them in Unicode
  isolates with `'-30%'.ltrIsolated` (`core/extensions/bidi.dart`) and force `TextDirection.ltr` on
  digit fields. Don't paste raw direction characters into source files.
- Prices: `price.asPrice` (groups thousands, already isolated) followed by `t('currency')`;
  `asSignedPrice` adds "+" or "-". Short dates: `DateFormat.MMMd(locale)..useNativeDigits = false`
  so Arabic uses the same digits as the rest of the app.
- Entrance animations: wrap list items in `FadeSlideIn` (delay grows with the index); loading
  placeholders in `Pulsing`; empty and error states use `StatusMessage`.
- Colors come from `AppColors`, image paths from `AppImages`. Don't hardcode them in widgets.
- User-visible text: `AppLocalization.translateKey(context, 'key')`, with the key in en/ar/fr json.
- HTTP: `DioHelper` (adds the saved token, except on the public auth calls in `Endpoints.public`),
  wrapped by `sendRequest` in repositories. Local storage: `PersistData` (flutter_secure_storage).
- Navigation: named routes, e.g. `Navigator.pushNamed(context, Routes.home)`.
- Toasts: toastification. Showcase hints: showcaseview 4.x (`ShowCaseWidget`).

## Commands

```bash
dart run build_runner build --force-jit   # --force-jit is required in this project
dart run flutter_native_splash:create     # after changing flutter_native_splash in pubspec.yaml
flutter analyze
flutter test
```

The lockfile needs Flutter 3.38.4 or newer.

Widget tests that load translations must call `setUp(rootBundle.clear)`: a file load cached by an
earlier test never completes in the next test.
Tests never call the API: `test/helpers/fake_auth_api.dart` has `FakeAuthApi` (set `answers`, read
`sent`) and `useFakeAuthApi()`, which the routes of login, register and confirm_email need (they read
`AuthRepository` from `DepInj`). `test/helpers/test_app.dart` has `testApp(route)` (French, no splash,
`/home` stubbed) and `waitForToasts`. Tests that save or read the session call
`FlutterSecureStorage.setMockInitialValues`.
Widget tests that show `CameraArea` must mock the `plugins.flutter.io/camera` channel (see
`add_product_test.dart`); otherwise the camera never answers, its spinner never stops and
`pumpAndSettle` times out.

To open a screen directly on an Android emulator (e.g. before navigation logic exists):

```bash
adb shell am start -n com.example.discount_shop/.MainActivity --es route /login
```

## Launch screen

- Native launch screen (before Flutter starts) is plain blue `#0056D7`, configured under
  `flutter_native_splash:` in `pubspec.yaml`. Android 12+ uses the transparent
  `assets/native_splash/blank.png` so the default launcher icon isn't shown.
- Then the Flutter `SplashScreen` (`features/splash`) shows the logo; it sets blue status and navigation bars.
  After `SplashScreen.duration` (4 s) it replaces itself with `/home` when a remembered session is
  saved, else with `/login` (`pushReplacementNamed`).

## Status / known issues

- Firebase is not configured yet, so every Firebase line in `main.dart` is commented out
  (marked `// Firebase`). Run `flutterfire configure`, then uncomment all of them together.
  Calling `NotificationServices` without `Firebase.initializeApp` crashes with `[core/no-app]`.
- The partner form's "Send my request" (become_partner) is an empty TODO waiting for the store onboarding.
- Products are fake (`HomeRepository`), and products added in the app are lost on restart.
  The "+" button after the quick tags does nothing yet.
- Transactions are fake (`HistoryRepository`); deleting only changes the list in memory.
  The microphone button shows "coming soon": voice search needs a speech-to-text package
  (and the RECORD_AUDIO permission, which the manifest currently removes).
- Scanner: `mobile_scanner` (QR codes only). A scanned or typed card turns the frame green, pauses
  the camera, then opens `/member-validation` with `(code: code, scanned: bool)` as the argument
  (`scanned` is false for manual entry). That screen pops with true when "Validate access" is
  tapped; the scanner then shows a toast (TODO: send the card and offer to the API) and scans again.
  `ScannerCubit` ignores codes while a card is shown. Every code returns the same fake member, and
  "No offer" (`MemberValidationCubit.noOffer`) is always added after the member's offers. Widget tests that show `ScannerView` can't use `pumpAndSettle` (no plugin, so the camera
  spinner never stops); pump in steps instead, as in `scanner_test.dart`.
- Camera: `camera` package (back camera, photos only). The app manifest removes the plugin's
  RECORD_AUDIO permission; iOS usage texts are in `Info.plist`. If camera access is refused, the
  camera area says so and the gallery button still works. The Android emulator's camera shows a
  virtual room.
- Store details, branch and discounts are fake and only kept in memory (`ProfileRepository`,
  `DiscountsRepository`). Appearance only shows "Light":
  dark mode isn't built, tapping it shows "coming soon".
- Widget tests that show the profile must call `PackageInfo.setMockInitialValues` and
  `FlutterSecureStorage.setMockInitialValues` (see `profile_test.dart`).
- Pinned packages: `equatable` 2.x (required by toastification), `showcaseview` 4.x (`ShowCaseWidget` is deprecated in 5.x).
- `lib/shared/utils/localization/app_ localization.dart` has a space in its file name.
