# Discount Shop

Flutter app (Dart ^3.9) in English, Arabic and French.

## Folder structure

```
lib/
├── main.dart              # app setup; app-wide cubits/blocs are registered in MultiBlocProvider here
├── core/
│   ├── constant/          # AppConstants, Endpoints, AppImages, Routes, strings, enums
│   │   └── theme/         # AppColors, AppTheme
│   └── extensions/        # bidi.dart (`ltrIsolated`), price.dart (`asPrice`, `toMinor`, `parseAmount`),
│                          # date.dart (`asApiDay`, `daysLabel`)
├── logic/                 # app-wide cubits/blocs used by many features (lang_cubit, user_cubit)
├── shared/
│   ├── utils/             # DioHelper, PersistData, AppRouter, DepInj, NotificationServices, localization,
│   │                      # functions.dart (pickGalleryImage, showToast, showErrorToast, errorMessage,
│   │                      # newIdempotencyKey), errors.dart (ApiException, sendRequest, sendDownload),
│   │                      # file_sharer.dart (FileSharer: hands a file to the phone's share sheet),
│   │                      # validators.dart (Validators, normalizePhone, parseCoordinates),
│   │                      # paginated.dart (Paginated, dataObject), session_scope.dart (SessionScope)
│   └── widgets/           # widgets used by several features (GradientButton, AppTextField,
│                          # LabeledTextField, PasswordField, FieldLabel, LanguageMenuButton, GridBackground,
│                          # TopGlow, OtpInput/OtpBox, ResendCodeRow, FadeSlideIn, StatusMessage, Pulsing,
│                          # CameraCircleButton, CameraMessage, DiscountSelector, PageHeader, ConfirmDialog,
│                          # ChoiceField, ChoiceSheet, InfoNotice, LoadMoreFooter, ProductPhoto,
│                          # BranchSelector, CoordinatesField, SelectChip)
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
login, register, confirm_email and forgot_password cubits and the app-wide `UserCubit`; `UserModel`),
`login` (route `/login`, optional argument: an email to type in; email + password, "Remember me", `LoginCubit`;
after refused credentials, a link that emails a new confirmation code),
`forgot_password` (routes `/forgot-password`, optional argument: an email to type in, and
`/reset-password`, argument `(email: ..., challengeId: ...)`; `ForgotPasswordCubit`, `ResetPasswordCubit`),
`register` (route `/register`: creates the account, `RegisterCubit`),
`confirm_email` (route `/confirm-email`, argument `(email: ..., challengeId: ...)`: the 6-digit code the
API emailed, `ConfirmEmailCubit`),
`become_partner` (the store onboarding, `OnboardingScreen` + `OnboardingCubit`, which `NavigationScreen`
shows instead of the tabs while the account has no store; route `/become-partner`: the business
application, `BecomePartnerCubit`, pops with the sent `StoreApplicationModel`; see Auth),
`navigation` (route `/home`: the bottom nav bar and its tabs, selected tab in `NavigationCubit`),
`home` (the first tab: while members can't see the store, its setup card first; then the store's
products, page after page, with category chips and each product's
discounts; `HomeCubit`), `products` (model only: `ProductsApi`, `ProductsRepository`, `ProductModel`,
used by home, add_product, discounts and member_validation),
`add_product` (route `/add-product`, optional argument: a gallery photo's path, or the `ProductModel`
to edit; camera or gallery photo + product form, `AddProductCubit`),
`history` (the second tab: the discounts applied in the store, with filters (period, completed or
cancelled, branch, discount: `HistoryFilterModel`, chosen in `HistoryFilterSheet`), a search in the loaded ones,
cancelling a recent one, and the buttons Statistics and Export (CSV); `HistoryCubit`),
`statistics` (route `/statistics`: the figures of a period, the busiest hours and the discounts or
branches compared; `StatisticsCubit`), `support` (routes `/support`: the account's messages to the
support team and their replies, `SupportCubit`; `/new-support-request`: writes one and pops with it,
`NewSupportRequestCubit`), `scanner` (the third tab: scan a member's
QR code or type its 20 digits, `ScannerCubit`), `profile` (the fourth tab: the store, settings and
log out, `ProfileCubit`; routes `/store-information` (optional argument: a missing setup step to go to
at once), `/change-branch` and `/add-branch`, optional
argument: the `BranchModel` to edit),
`staff` (route `/staff`: the people who work in the store, `StaffCubit`; `/staff-member`, optional
argument: the `StaffModel` to change; `StaffMemberCubit`),
`discounts` (the API's "offers": route `/add-discount`, optional argument: the `DiscountModel` to edit
or the `ProductModel` a new one is about; `/manage-discounts`; `/discount-coupons`, argument: the
`DiscountModel` whose coupon codes are shown; `DiscountsCubit`, `CouponsCubit`),
`member_validation` (route `/member-validation`, argument `(code: ..., scanned: bool)`: the member of a
card, the discounts they can use here, and applying one; `MemberValidationCubit`), `splash`.

Flow: splash → `/home` when a remembered session is saved, else login. Login → home. The login's
"Become a Partner" link → register → confirm_email → home. The login's "Forgot password?" →
forgot password → reset password → login. The login's "Get a new code" (shown after refused
credentials) → confirm_email → home. Screens that open home use
`pushNamedAndRemoveUntil`, so back doesn't return to the forms. Home without a store shows the
onboarding: "Send a request" → become_partner → back to the onboarding, which shows the application
under review; once a store gives the account access, the tabs open. Scanner → member validation →
apply a discount → back to the scanner, which puts the new redemption first in the history and
scans again. History → Statistics (also in the profile's Discounts section) → statistics; Export →
the share sheet. Profile → Help → "Contact support" (also on the onboarding) → support → new message
→ back to the support list, which shows it first.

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
- Forgot password: `POST auth/forgot-password` (email) returns a `challenge_id`, the same for an
  email without an account (no code is sent then, so nobody can tell which emails exist). The code
  goes only to confirmed accounts. The reset screen sends `POST auth/verify` with challenge_id, code,
  device_name, password and password_confirmation, which answers `{"message": ...}` and signs the
  account out on every device; the app then opens `/login` with the email typed in. Its resend calls
  forgot-password again (every 60 s). The login passes its typed email to `/forgot-password`.
- Account: `GET auth/me` (the saved token) returns `{"data": {id, name, first_name, last_name, phone,
  phone_verified_at, email, locale, email_verified_at}}` → `UserModel`. The app-wide `UserCubit`
  (`lib/logic/user_cubit`) holds it: `NavigationScreen` loads it when it opens, which also checks the
  saved token. A 401 or 403 (expired or revoked token, suspended account) clears the session and
  emits `UserSignedOut(error)`; no connection only emits `UserError` (the session is kept). The
  profile's ACCOUNT section shows it (`AccountCard`, with Retry on errors).
- Leaving the app: the profile's "Log out" calls `UserCubit.signOut()`. `NavigationScreen` is the one
  place that reacts to `UserSignedOut`: toast when there is an error, `/login`, then it resets
  `UserCubit`, `ProfileCubit`, `DiscountsCubit`, `HomeCubit`, `HistoryCubit`, `ScannerCubit` and the
  selected tab. While the login comes in it keeps showing the tab it was on (building another tab
  would load the old account's data again), or the onboarding when it was there. The data cubits mix in `SessionScope`: `reset()` starts
  a new session and drops the answers of calls sent before it; `ProfileRepository.clear()` does the
  same for its caches. Give any new app-wide cubit that holds account data the same treatment.
- Errors: `sendRequest` (`errors.dart`) turns any non-2xx answer or network failure into an
  `ApiException` (type + the server's field errors); cubits emit it in their failure state and
  screens show it with `showErrorToast`. DioHelper sends `Accept-Language` (the app language, set by
  `LangCubit`), so the server's validation messages are already translated and shown as they are;
  technical ones (5xx, timeouts, 429...) use the app's `error_*` texts. Forms check the API's rules
  first (`Validators`) and show the server's field errors under the matching field until it's edited.
- Store onboarding: an account without a store (`GET store/context` empty, `ProfileNoStore`) sees
  `OnboardingScreen` instead of the tabs. It reads `GET store/onboarding` (has_store_access,
  staff_status, latest_application: pending, approved, or rejected with its reason) and offers
  "Open my own store" (the become_partner form: `POST store/applications` with idempotency_key,
  company_name, business_category_id, branch_count, address, latitude and longitude when typed,
  terms_accepted; hidden while an application is pending or approved) and "Work at a store" (the
  account's email, for the owner to add to their staff). The contact details are the account's
  (the API refuses with 422 when first name, last name or phone are missing; `PUT store/account`,
  which completes them, isn't built: accounts made in this app always have them). A 409 means the
  account already owns a store. It checks again on "Check again", on pull to refresh and when the
  app comes back to the foreground; once has_store_access is true it loads the store and the tabs
  open with fresh data (home, history and discounts are reset). Admins approve applications in the
  backend.
- An account that left before confirming its email gets "Invalid credentials" (422) at the login.
  After such an answer the login shows "Email not confirmed yet? Get a new code": it sends
  `POST auth/registration-code` with the typed email (the API answers the same for any email) and
  opens confirm_email with the new challenge.
- "Continue with Google" shows "coming soon": the API has no Google sign-in.
- Support (with or without a store): `GET auth/support-requests` (newest first, 20 per page:
  topic, message, status open or resolved, the team's reply) and `POST auth/support-requests`
  (idempotency_key, topic ≤ 150, message ≤ 5000; 201, or 200 with the same message when the same
  key and content are sent again; 409 when the key was used for another message; 429 after 5 a
  minute). `NewSupportRequestCubit` reuses the key when the same message is sent again. Admins
  answer in the backend.

## Store (API)

- `ProfileRepository(ProfileApi())` reads `GET store/context` (the stores the partner owns or works
  at, with their permissions) and loads the owned one, else the first, with
  `GET store/shops/{shop}` → `ShopModel` (+ `StoreAccessModel`). No store yet →
  `ProfileState.noStore` (the profile says so; the store pages stay closed). Errors →
  `ProfileError(error)`, shown with its reason and Retry. The real answer has no rating, branches or
  distance (only when loaded): those fields stay optional.
- Store information page: hero (logo, name, status chip, "visible to members"), the setup card
  (`setup.missing`: name, business_category_id, public_phone, active_branch; tapping a step focuses
  its field or opens the category list; `StoreSetupCard`, in `shared/widgets`), then the form (GENERAL: name, category, description;
  CONTACT: public phone, public email, website). Save sends `PUT store/shops/{shop}`
  (`ShopUpdateModel`: empty optional fields are sent as null, the phone normalized, "https://"
  added to the website); server errors go under their field. The category list comes from
  `GET business-categories` (every page, loaded once). The logo is sent at once when picked
  (`POST store/shops/{shop}/logo`, multipart "image", jpg/png/webp ≤ 2048 px).
- Editing needs the `manage_profile` permission (owners have it) and an active store; otherwise the
  page is read only with a notice. Store statuses: pending, active, suspended.
- Pictures: the API builds their URLs from its APP_URL (`http://localhost:8000`); always show them
  through `Endpoints.mediaUrl(url)`, which points them at the API's host (10.0.2.2 on the emulator).
- Branches: `GET store/shops/{shop}/branches` (every page) → `BranchModel` (owners get every branch,
  staff the ones assigned to them). The branch the partner works in (cards are checked and discounts
  applied there) is chosen in "Change branch" and kept on the phone (`PersistData.saveBranchId`);
  otherwise, or once it's no longer active, the first active branch. Inactive branches can't be
  chosen. Adding (`POST`) and editing (`PUT .../branches/{branch}`: name, address, wilaya, latitude,
  longitude, active) need `manage_branches`; the first branch's form starts from the store's
  `setup.first_branch_prefill`, and saving reloads the store (its setup changes).
- `ProfileRepository` is also the store the other repositories work in: they ask it for `shopId()`
  and `branchId()`, which throw an ApiException of type `noStore` or `noBranch`. Everything that
  needs the store while it loads (at start: the profile, the products and the discounts) shares
  one `store/context` request.
- Staff (`manage_staff`; profile → Account → Staff): `GET store/shops/{shop}/staff` (every
  assignment: active, pending until the person signs up in this app with that email and confirms
  it, or revoked; a manager who isn't the owner sees the staff of their own branches), `POST`
  (name, email, permissions, branch_ids: the API creates the account if needed and emails the
  person; 409 when they're already in the staff), `PUT .../staff/{user}` (permissions, branch_ids;
  also gives a revoked member their access back) and `DELETE .../staff/{user}` (removes the
  access, keeps the account). The form offers only the permissions the partner has and the store's
  active branches; a new member starts with redeem and view_history in the current branch. The
  partner's own row (a manager who isn't the owner) can't be opened.

## Products, discounts, cards and history (API)

- Money is in centimes (`*_minor`; `toMinor` and `parseAmount` in `price.dart`), percentages in
  hundredths of a percent (1500 = 15 %). Lists come 20 per page (`Paginated`; `Paginated.all` loads
  every page) and show `LoadMoreFooter` at the end. Products, discounts and coupons send the
  `version` they were loaded with: a 409 is `ApiErrorType.conflict`, and the cubit reloads them so
  the next try works. 503 is `ApiErrorType.unavailable`.
- Permissions come from `GET store/context` (`StoreAccessModel`): `manage_profile`,
  `manage_products`, `manage_offers`, `manage_branches`, `manage_staff`, `redeem`, `view_history`,
  `cancel_redemptions`. Owners have them all; the screens hide what the partner can't do.
- Products: `GET store/shops/{shop}/products` (newest first, archived ones left out, `category_id`
  filter), `POST` (waits for review: pending, then approved or rejected), `PUT .../{product}`,
  `DELETE .../{product}` (archives it). Photos: `POST store/products/{product}/images` (multipart
  "image") and `DELETE .../images/{media}`; a new photo replaces the old ones, and a photo the API
  refuses leaves the product saved (`photoError`). Product categories: `GET categories` (not the
  business categories). Discounts can only be about approved products.
- Discounts (the API's "offers"): `GET`/`POST store/shops/{shop}/offers`, `PUT .../offers/{offer}`,
  `PATCH .../offers/{offer}/state` (`paused`). `DiscountType`: percentage, fixed,
  product_percentage, product_fixed, special_price, buy_get, bundle (shown, not offered in the
  form), descriptive. New discounts, and changed rejected ones, wait for review; a discount is live
  (`isLive`) when approved, not paused, and within its dates and schedule. A new discount applies to
  every active branch unless the partner chooses. Its `input_mode` (purchase_total, items or manual)
  says what the purchase form asks when it's applied.
- Coin cost: an administrator sets each discount's `coin_cost` (coins taken from the member per
  use) when approving it (`CoinCostLabel` shows it). A change to what members get (type, value,
  minimum, cap, product, quantities, coupon requirement, a descriptive one's text:
  `DiscountInputModel.changesBenefitOf`) clears it and sends the discount back for review, so the
  form asks first. Without a cost a discount can't be applied (`usableAt`). Redemptions send
  `expected_coin_cost`; a 409 means it changed: `MemberValidationCubit` reloads the discounts.
  The member needs enough coins in the current period (422 otherwise); cancelling gives them back.
- Coupon codes, for discounts with `coupon_required`: `GET .../offers/{offer}/coupons`,
  `POST .../offers/{offer}/coupon-batches` (random codes, or one code the partner chooses, each
  usable N times; sent with an idempotency key, reused when the same request is sent again) and
  `PATCH .../coupons/{coupon}/state` (`active`).
- Member cards: the QR code holds 20 digits, the 12-digit card number then an 8-digit code that
  changes every 30 s, so manual entry needs the 20 digits shown at that moment
  (`ScannerCubit.cardCode` accepts spaces, dashes or a link around them). `POST store/cards/verify`
  (branch_id, card_code) → `MemberModel` (membership: active, expiring_soon, grace, expired or
  none); 422 means an invalid or expired code or a blocked card (the server's message says which),
  404 an unknown card. Checking cards needs `redeem`
  and an active branch: the scanner says so otherwise.
- Applying a discount: `POST store/redemptions` (idempotency key, branch, offer, the purchase, the
  coupon code when needed) → `RedemptionModel` (purchase, discount, to pay). The cubit reuses the key
  when the same purchase is sent again, so a retry can't apply it twice. 503 when the member's coin
  price isn't configured on the server.
- History: `GET store/shops/{shop}/redemptions` (newest first; `HistoryFilterModel.toQuery`: `date`
  for one day or `from` and `to`, both included, `status` completed or cancelled, `branch_id`,
  `offer_id`); the search only filters the loaded ones. The sheet offers the branches when there are
  several, and the approved (or suspended) discounts that `DiscountsCubit` holds (the home tab loads
  it) when there are several: pending or rejected ones were never applied. Days are written with
  `asApiDay` (always these digits). `POST store/redemptions/{id}/cancel` (a reason is required)
  works for 15 minutes (`AppConstants.cancelWindow`) and gives the member their coins back. Both need
  `view_history` (staff see their own branches).
- Export: `GET store/shops/{shop}/redemptions/export` (the history's filters) answers a UTF-8 CSV
  file (id, shop_id, branch_id, offer_id, status, purchase_minor, discount_minor, coins_spent,
  coins_returned, coin_return_status, created_at, cancelled_at). `DioHelper.download` gets it in
  bytes and `sendDownload` reads the JSON errors from them: 422 when more than 10 000 match, 429
  after 6 a minute. The history screen hands it to `FileSharer` (`share_plus`), named
  `HistoryFilterModel.exportName`, e.g. `transactions_2026-12-01_2026-12-10.csv`.
- Statistics: `GET store/shops/{shop}/redemptions/statistics` (`from` and `to`, at most 366 days,
  the last 30 days without them; `branch_id`; `group_by` offer or branch, 20 rows a page with
  `page`; it also takes `offer_id`, which the app doesn't send) → `StatisticsModel`: the summary (transactions, unique members, repeat members and their
  rate, discounts given in centimes, transactions without an amount), 24 hourly counts and the
  peak hours (Algeria's time), and the comparison. Only completed redemptions count. Needs
  `view_history`; 403 when the store is suspended; 429 after 20 a minute.

Nav bar tabs are the `NavTab` enum (`core/constant/enums.dart`): home, history, scanner, profile.
`NavigationScreen` keeps them in an `IndexedStack` (in `NavTab` order) so tabs keep their state.
A tab is built the first time it's opened, so it loads its data and plays its entrance animation
when the partner sees it.
`ScannerScreen` gets `active` (its tab is selected): the camera only runs while the tab is shown and
the app is in the foreground, since `IndexedStack` keeps the tab alive.
Switch tabs from anywhere with `context.read<NavigationCubit>().selectTab(NavTab.x)`.

Profile tab: the store header, Account (store information, change branch, staff when the partner
may manage it), Discounts (add, manage, statistics when the partner may view the history),
App settings (language switch for en/fr/ar, appearance), Help (contact support) and log out. Every
data cubit is app-wide
(in `main.dart`: home, history, scanner, profile, discounts) so the pages they open share their data
with the tabs; `NavigationScreen` loads the store at start, since every tab needs it. The store pages
open only once the store is loaded. Log out asks first, then signs out through `UserCubit` (see
Auth).
The app version under the button comes from `package_info_plus` (the version in `pubspec.yaml`).

Adding a product: the home "Add a product" button opens `AddProductOptions` (camera or gallery).
Gallery picks the photo first and passes its path as the `/add-product` route argument; camera opens
`/add-product` with the live camera. Tapping a product shows its details and discounts, with Edit
(`/add-product` with the `ProductModel`), Archive and "Add a discount" (`/add-discount` with the
product), each when the partner has the permission. The screen pops with the saved `ProductModel`,
which home puts in `HomeCubit`. `AddProductCubit`, `CouponsCubit`, `MemberValidationCubit`,
`BecomePartnerCubit`, `StaffCubit`, `StaffMemberCubit`, `StatisticsCubit`, `SupportCubit` and
`NewSupportRequestCubit` are created in `AppRouter` for their route,
not in `main.dart`, so every visit starts fresh; do the same for other cubits that belong to one
screen visit. `NavigationScreen` creates the `OnboardingCubit` while it shows the onboarding.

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
`sent`; `meResponse()` and `unauthenticated()` are ready-made answers) and `useFakeAuthApi()`, which
the routes of login, register, confirm_email and forgot_password need (they read `AuthRepository`
from `DepInj`).
Tests that show `NavigationScreen` or `ProfileScreen` also provide a `UserCubit` and answer `me`
(`AppCubits` and `FakeApis` below do).
`test/helpers/fake_profile_api.dart` has `FakeProfileApi`, which starts with the store "PC Store - SBA"
as the API answers it (`storeContextResponse`, `shopResponse`, `noStoreResponse`,
`categoriesResponse`, `branchesResponse` with three branches, the third inactive). The store's
other APIs have fakes too, built on `FakeApi` (`fake_api.dart`: `answers` by method name, a
`Response`, a `DioException` or a function of what was sent; `sent(method)`, `count(method)`;
`dataResponse`, `pageResponse`): `FakeProductsApi` (`productJson`, three products),
`FakeDiscountsApi` (`offerJson`, `couponJson`, three discounts), `FakeHistoryApi`
(`redemptionJson`, two redemptions; its export answers `exportCsv`, `csvResponse` and `bytesError`
make others), `FakeMemberValidationApi` (`cardCode`, `cardResponse`),
`FakeBecomePartnerApi` (`onboardingResponse`: no store and no application unless told otherwise;
`applicationId`), `FakeStaffApi` (`staffJson`, `staffResponse`, `defaultStaff`: Karim active, Sara
pending, Yacine revoked), `FakeStatisticsApi` (`statisticsJson`: 42 transactions, busiest at 18:00,
one page of comparison unless `pages: 2`; `figuresJson`) and `FakeSupportApi` (`supportRequestJson`,
`defaultSupportRequests`: one open, one answered). `FakeFileSharer` (`apis.fileSharer`) keeps what
the export shared.
`test/helpers/store_app.dart` puts them together: `useFakeApis()` registers repositories on the fakes
in `DepInj` (the routes read them there), `AppCubits` builds the app-wide cubits on them, and
`storeApp(cubits, home: ...)` shows a page with the app's routes, in French.
`tester.ensureVisible` scrolls at the next frame: pump before tapping. It brings the item to the
top of its list, so what was above it may be off the screen afterwards. Finders skip what a list
builds below the screen (its cache area): use `skipOffstage: false` with `ensureVisible` there.
`AppLifecycleListener` asserts the platform's order of states (inactive, hidden, paused, and back).
Horizontal chip rows build only the chips near the screen, and the test font is wide: scroll a chip
into view in its row before tapping it (`tapChip` in `statistics_test.dart`). A `LoadMoreFooter`
with more pages spins, so `pumpAndSettle` would time out: fakes answer a single page unless a test
asks for more.
Tests can't load network pictures (every HTTP call answers 400): a test that shows an uploaded logo
calls `tester.takeException()` (see the logo test in `profile_test.dart`).
`test/helpers/test_app.dart` has `testApp(route)` (French, no splash, `/home` stubbed),
`waitForToasts` and `useDesignScreen`. A test that stops before its `waitForToasts` (a failure)
leaves a toast open, and the next tests of the file then find none of theirs: fix the first failure. Tests that save or read the session call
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
- Scanner: `mobile_scanner` (QR codes and the common barcodes). A scanned or typed card turns the
  frame green, pauses the camera, then opens `/member-validation` with `(code: code, scanned: bool)`
  as the argument (`scanned` is false for manual entry). That screen pops with the
  `RedemptionModel` once a discount is applied; the scanner then adds it to `HistoryCubit` and scans
  again. `ScannerCubit` ignores codes while a card is shown; a code that isn't a member card is said
  once in a toast. Widget tests that show `ScannerView` can't use `pumpAndSettle` (no plugin, so the
  camera spinner never stops); pump in steps instead, as in `scanner_test.dart`.
- Camera: `camera` package (back camera, photos only). The app manifest removes the plugin's
  RECORD_AUDIO permission; iOS usage texts are in `Info.plist`. If camera access is refused, the
  camera area says so and the gallery button still works. The Android emulator's camera shows a
  virtual room.
- Appearance only shows "Light": dark mode isn't built, tapping it shows "coming soon".
- Widget tests that show the profile must call `PackageInfo.setMockInitialValues` and
  `FlutterSecureStorage.setMockInitialValues`, and use the fake APIs (`useFakeApis`, see
  `profile_test.dart`).
- Pinned packages: `equatable` 2.x (required by toastification), `showcaseview` 4.x (`ShowCaseWidget` is deprecated in 5.x).
- `share_plus` 13 (`SharePlus.instance.share(ShareParams(...))`) is used only in `FileSharer`; tests
  register `FakeFileSharer` instead.
- `lib/shared/utils/localization/app_ localization.dart` has a space in its file name.
