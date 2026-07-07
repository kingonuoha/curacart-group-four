# Cura Cart — Fix Implementation Plan

## Objective
Address every gap identified in the analysis report across typography, visual design fidelity, asset pipeline, data architecture, navigation consistency, and testing.

## Phase 0 — Foundation Fixes
*These must come first because later phases depend on them.*

### 0.1 Add `google_fonts` dependency
- **File:** `pubspec.yaml`
- **Action:** Add `google_fonts: ^6.2.1` under `dependencies`.
- **Why:** Required to load Be Vietnam Pro at runtime. The theme already references `'Be Vietnam Pro'` but the font is not bundled and no package provides it.
- **Verification:** `flutter pub get` succeeds.

### 0.2 Configure Google Fonts in the theme
- **File:** `lib/app/app_theme.dart`
- **Action:** Replace static `fontFamily: 'Be Vietnam Pro'` with `GoogleFonts.beVietnamProTextTheme()` or use `GoogleFonts.beVietnamPro()` for the top-level `ThemeData(fontFamily: ...)`.
- **Why:** `google_fonts` downloads the font on first use and caches it. Without this, the app silently falls back to the system font.
- **Note:** Wrap the `ThemeData` factory so it is async-safe or use the `TextTheme` override approach so the font is available immediately after first load.
- **Verification:** Visual inspection — text on any screen renders in Be Vietnam Pro.

### 0.3 Declare asset directories
- **File:** `pubspec.yaml`
- **Action:** Add these asset declarations under `flutter:`:
  ```yaml
  assets:
    - assets/data/default_database.json
    - assets/images/brand/
    - assets/images/medicines/
    - assets/images/illustrations/
  ```
- **Why:** Flutter only bundles declared assets. Without declarations, runtime `AssetImage` lookups fail silently.
- **Verification:** `flutter analyze` shows no missing-asset warnings.

### 0.4 Generate placeholder product images
- **New files under** `assets/images/medicines/`
- **Action:** Create simple PNG placeholders for each medicine listed in `default_database.json`. Use a consistent solid-color square with the medicine name overlaid. Recommended approach: generate via a Dart script or use a small set of generic pill/bottle SVGs converted to PNG.
- **Minimum set:** `paracetamol.png`, `vitamin_c.png`, `aspirin.png`, `omega_3.png`, `amoxicillin.png`, `hydrocortisone.png`, `salbutamol.png`, `chloramphenicol.png`.
- **Why:** `MedicineImageTile` and `MedicineCard` reference `medicine.icon` as a Material icon fallback, but the design shows product imagery. Placeholders bridge the gap until real product photos are provided.
- **Verification:** Grids on Home, Catalog, and Details show distinct images per medicine instead of generic icons.

### 0.5 Create Onboarding and empty-state illustration placeholders
- **New files under** `assets/images/illustrations/`
- **Action:** Add generic placeholder illustrations: `onboarding_1.png`, `onboarding_2.png`, `onboarding_3.png`, `empty_cart.png`, `empty_orders.png`. Use simple geometric compositions on a light background.
- **Why:** The onboarding screen uses Material icons for its hero area; the design shows actual illustrations.
- **Verification:** Onboarding slides show illustration images.

### 0.6 Add the brand logo placeholder
- **New file:** `assets/images/brand/logo.png`
- **Action:** Generate a teal rounded-square with a white medical cross matching the SVG in `docs/Designs/curacare_icon_logo_teal_square/code.html`.
- **Why:** The current `BrandLogo` widget renders `Icons.add_rounded` which is a plus sign, not a medical cross.
- **Verification:** Splash, Login, and Registration show the correct medical-cross logo.

---

## Phase 1 — Visual Design Alignment
*Fix every screen to match its design reference.*

### 1.1 Splash screen
- **File:** `lib/features/onboarding/splash_screen.dart`
- **Changes:**
  1. Replace `CircularProgressIndicator` with a custom painter or a `Stack` + `Transform.rotate` + `SizedBox` ring that matches the mint-green SVG arc in the design. Use `secondaryContainer` as the track and `Color(0xFF34C6A0)` as the arc colour.
  2. Keep the brand name as "Cura Cart" (intentional product name).
  3. Keep the tagline "Your pharmacy, simplified".
- **Verification:** Loading indicator is a circular arc, not a Material spinner.

### 1.2 Onboarding screen
- **File:** `lib/features/onboarding/onboarding_screen.dart`
- **Changes:**
  1. Replace the `Container` + Material icon hero area with an `Image.asset` pointing to `assets/images/illustrations/onboarding_{1,2,3}.png` for each slide.
  2. Change the "Next" / "Get Started" button background from `primary` to `primaryContainer`. Override the `PrimaryButton` or use a custom `ElevatedButton` with `styleFrom(backgroundColor: AppColors.primaryContainer)`.
  3. Change inactive dot colour to `AppColors.outlineVariant.withValues(alpha: 0.5)` to match design.
- **Verification:** Onboarding shows illustration images, dots use design colours, button is teal-container.

### 1.3 Login screen
- **File:** `lib/features/auth/login_screen.dart`
- **Changes:**
  1. Set input fields to 52px height: wrap `AppTextField` in a `SizedBox(height: 52)` or add a `height` parameter to `AppTextField`.
  2. Add `GoogleFonts.beVietnamProTextTheme()` to override input text style if needed.
  3. Keep the "Forgot password?" dialog behaviour (it is informational-only for the local demo).
- **Verification:** Inputs are visually taller, matching the design's 52px fields.

### 1.4 Registration screen
- **File:** `lib/features/auth/registration_screen.dart`
- **Changes:**
  1. Change "Create Account" button background from `primary` to `primaryContainer`. Apply the same override as 1.2.2.
  2. Apply 52px height to inputs as in 1.3.1.
- **Verification:** Button uses `primaryContainer`, inputs are taller.

### 1.5 Home screen
- **File:** `lib/features/home/home_screen.dart`
- **Changes:**
  1. Add decorative blur shapes to the promotional banner: use two `Positioned` + `Container` with `BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.1))` and `blurRadius` to replicate the design's background circles.
  2. Ensure the profile avatar area is navigable to Profile tab — already implemented via `onTabChange(3)`.
- **Verification:** Banner has subtle decorative circles. Profile avatar navigates to Profile tab.

### 1.6 Catalog screen
- **File:** `lib/features/catalog/catalog_screen.dart`
- **Changes:**
  1. Change selected `CategoryPill` fill from `primary` to `primaryContainer`. Modify `CategoryPill.selectedColor` in `app_widgets.dart` or pass a custom colour parameter.
  2. Keep everything else as-is.
- **Verification:** Selected category pill uses `primaryContainer` background, matching the design.

### 1.7 Medicine Details screen
- **File:** `lib/features/catalog/medicine_details_screen.dart`
- **Changes:**
  1. Change the hero image `Container` from fixed height to `aspectRatio: 1` using `AspectRatio` widget so it behaves like the design's `aspect-square`.
  2. Change category/stock `Chip` widgets to `Container` with `StadiumBorder()` to get `rounded-full` pills.
  3. Change the `BottomNavBar` cart icon tap from `Navigator.pop()` to `Navigator.pop()` — actually this should navigate to the Cart tab. Best approach: pop to the AppShell and switch to cart index, or use a callback. Consider adding a callback parameter or popping with a result that the shell reads.
- **Verification:** Image area is square, pills are fully rounded, cart icon navigates correctly.

### 1.8 Cart screen — item tile
- **File:** `lib/features/cart/cart_screen.dart`
- **Changes:**
  1. Reduce `MedicineImageTile` height from 82 to 56 in `_CartItemTile` to match the design's 56x56 thumbnail.
- **Verification:** Cart item thumbnails are 56px tall.

### 1.9 Order History screen
- **File:** `lib/features/orders/order_history_screen.dart`
- **Changes:**
  1. Add the brand icon (logo image) to the `ScreenHeader` leading area and a notification icon to the trailing area.
  2. Change the "Shop Now" button in `_NoMoreOrdersCard` from `Navigator.pop()` to a proper navigation: either push the catalog or pop back to the shell and switch tab.
- **Verification:** Header shows logo icon and notification bell. "Shop Now" navigates to catalog.

### 1.10 Profile screen
- **File:** `lib/features/profile/profile_screen.dart`
- **Changes:**
  1. Keep notification icon in the header area or ensure the shell's bottom nav provides sufficient notification affordance (current implementation is acceptable since the shell shows notifications on every tab).
- **Verification:** Header area is complete.

---

## Phase 2 — Shared Widget Improvements
*Fix reusable components used across screens.*

### 2.1 BrandLogo — proper medical cross
- **File:** `lib/shared/widgets/app_widgets.dart` — `BrandLogo`
- **Changes:**
  1. Replace `Icon(Icons.add_rounded, ...)` with a `CustomPaint` or `Stack` of two `Container` widgets (vertical bar + horizontal bar) that form a white cross on the teal rounded-square background.
  2. Alternatively, use the placeholder `logo.png` asset via `Image.asset`.
- **Verification:** Logo renders as a medical cross, not a plus sign.

### 2.2 PrimaryButton — accept optional backgroundColor
- **File:** `lib/shared/widgets/app_widgets.dart` — `PrimaryButton`
- **Changes:**
  1. Add an optional `Color? backgroundColor` parameter. When provided, override the `ElevatedButton`'s background colour. This lets callers use `primaryContainer` for onboarding/registration without duplicating button code.
- **Verification:** Onboarding and Registration can pass `AppColors.primaryContainer` as background.

### 2.3 CategoryPill — configurable selected colour
- **File:** `lib/shared/widgets/app_widgets.dart` — `CategoryPill`
- **Changes:**
  1. Add an optional `Color? selectedColor` parameter that overrides `selectedColor`. Default to `AppColors.primary` for backward compatibility; catalog passes `AppColors.primaryContainer`.
- **Verification:** Catalog pills use `primaryContainer` when selected; any future usage defaults to `primary`.

### 2.4 AppTextField — configurable height
- **File:** `lib/shared/widgets/app_widgets.dart` — `AppTextField`
- **Changes:**
  1. Wrap the `TextField` in a `SizedBox` whose height is driven by an optional `height` parameter (default 48, design calls for 52 on auth screens).
- **Verification:** Login and Registration can pass `height: 52` to match design.

---

## Phase 3 — Data & Persistence Layer
*Add a proper storage boundary so the app is backend-ready.*

### 3.1 Create core/storage/local_database.dart
- **New file**
- **Contents:** An abstract `LocalDatabase` interface defining methods: `load()`, `persist()`, `getMedicines()`, `getCategories()`, `getCart()`, `saveCart()`, `getOrders()`, `saveOrder()`, `getUsers()`, `saveUser()`, `getSettings()`, `saveSettings()`.
- **Why:** The implementation plan called for a replaceable data layer. Currently `AppState` does everything. Extracting an interface lets a future backend class implement the same methods.

### 3.2 Create core/storage/local_database_repository.dart
- **New file**
- **Contents:** A `SharedPreferencesDatabase` class that implements `LocalDatabase` using one JSON string key in `SharedPreferences` (same mechanism as current `AppState.persist` / `_hydrate`).
- **Why:** Moves persistence logic out of `AppState` and into a dedicated repository.

### 3.3 Refactor AppState to use the repository
- **File:** `lib/core/models/app_state.dart`
- **Changes:**
  1. Accept a `LocalDatabase` instance in the constructor.
  2. Delegate `load()` and `persist()` to the repository.
  3. Remove direct `SharedPreferences` references from `AppState`.
- **Why:** Decouples state management from storage. `AppState` becomes a pure `ChangeNotifier` that coordinates business logic; the repository handles I/O.

### 3.4 Add schema version validation
- **File:** `lib/core/storage/local_database_repository.dart`
- **Action:** During `load()`, compare `json['schemaVersion']` against the current version. If it is older, run a migration function. For now, only version 1 is supported, so a warning log is sufficient.
- **Why:** Without this, future schema changes will silently corrupt persisted data.

---

## Phase 4 — Navigation & Routing
*Make navigation consistent and complete.*

### 4.1 Add all named routes to the router
- **File:** `lib/app/cura_cart_app.dart`
- **Changes:**
  1. Add `OrderHistoryScreen.route` to the named routes map, or route it through `onGenerateRoute` like `MedicineDetailsScreen`.
  2. Do the same for any future pushed screens.

### 4.2 Make OrderHistoryScreen use named routing
- **File:** `lib/features/orders/order_history_screen.dart` and `lib/features/profile/profile_screen.dart`
- **Changes:**
  1. Change `Navigator.push(MaterialPageRoute(...))` to `Navigator.pushNamed(context, OrderHistoryScreen.route)`.
  2. Ensure the route is registered in `cura_cart_app.dart`.

### 4.3 Make Details cart icon navigate properly
- **File:** `lib/features/catalog/medicine_details_screen.dart`
- **Changes:**
  1. Change the cart icon button onPressed from `Navigator.pop()` to: pop back and then signal the app shell to switch to the cart tab. One clean approach: pop with a result value (e.g., `true`) and let the calling screen (HomeScreen/AppShell) handle tab switching.
- **Verification:** Tapping the cart icon on the details screen goes to the cart view, not back to the previous screen.

---

## Phase 5 — Testing & Verification

### 5.1 Add model serialization tests
- **File:** `test/models/app_models_test.dart` (new)
- **Tests for:** `Medicine`, `Category`, `CartItem`, `OrderItem`, `LocalOrder`, `LocalUser` — each `fromJson`/`toJson` round-trips correctly.

### 5.2 Add storage repository tests
- **File:** `test/storage/local_database_test.dart` (new)
- **Tests for:** `SharedPreferencesDatabase` — loading from asset JSON, persisting, round-trip data integrity.

### 5.3 Add AppState unit tests
- **File:** `test/state/app_state_test.dart` (new)
- **Tests for:** `login()`, `register()`, `addToCart()`, `updateQuantity()`, `removeFromCart()`, `clearCart()`, `checkout()`, `setDarkMode()`, `updateProfile()`, `logout()`.

### 5.4 Add widget smoke tests
- **File:** `test/widgets/screens_test.dart` (new)
- **Tests for:** Each screen renders without crashing, dependencies are wired (AppStateScope is present).

### 5.5 Run `flutter analyze` and fix all issues
- **Command:** `flutter analyze`
- **Action:** Fix every warning and error. Pay special attention to unused imports, missing const constructors, and potential null safety issues.

### 5.6 Run existing tests and new tests
- **Command:** `flutter test`
- **Action:** All tests pass.

---

## Phase 6 — Polish and Edge Cases

### 6.1 Add user feedback for all cart actions
- **Files:** `lib/features/cart/cart_screen.dart`, `lib/features/catalog/catalog_screen.dart`, `lib/features/home/home_screen.dart`, `lib/features/catalog/medicine_details_screen.dart`
- **Verify:** Every add-to-cart, remove-from-cart, clear-cart, checkout, and logout action shows a SnackBar. Currently most do; verify every path.

### 6.2 Ensure quantity never goes below 1
- **File:** `lib/shared/widgets/app_widgets.dart` (QuantityStepper) and `lib/core/models/app_state.dart` (updateQuantity)
- **Verify:** Minus button is disabled at quantity 1. `updateQuantity` rejects values < 1. Already implemented; verify no edge cases exist.

### 6.3 Ensure cart badge updates reactively
- **File:** `lib/shared/widgets/app_widgets.dart` (BottomNav)
- **Verify:** The cart badge count comes from `state.cartCount`. Since `AppState extends ChangeNotifier` and the app uses `AnimatedBuilder`, it should update. Verify by adding to cart and watching the badge.

### 6.4 Add a dedicated Checkout confirmation screen (optional enhancement)
- **New file:** `lib/features/checkout/checkout_screen.dart`
- **Why:** Currently checkout is a one-click action. A confirmation screen showing delivery address, order summary, and a "Place Order" button makes the flow feel complete. This can be deferred if scope is tight.
- **Priority:** Low (nice-to-have).

---

## Summary of New Files to Create

| # | File | Purpose |
|---|------|---------|
| 1 | `assets/images/brand/logo.png` | Medical cross logo |
| 2 | `assets/images/medicines/paracetamol.png` | Product placeholder |
| 3 | `assets/images/medicines/vitamin_c.png` | Product placeholder |
| 4 | `assets/images/medicines/aspirin.png` | Product placeholder |
| 5 | `assets/images/medicines/omega_3.png` | Product placeholder |
| 6 | `assets/images/medicines/amoxicillin.png` | Product placeholder |
| 7 | `assets/images/medicines/hydrocortisone.png` | Product placeholder |
| 8 | `assets/images/medicines/salbutamol.png` | Product placeholder |
| 9 | `assets/images/medicines/chloramphenicol.png` | Product placeholder |
| 10 | `assets/images/illustrations/onboarding_1.png` | Onboarding art |
| 11 | `assets/images/illustrations/onboarding_2.png` | Onboarding art |
| 12 | `assets/images/illustrations/onboarding_3.png` | Onboarding art |
| 13 | `assets/images/illustrations/empty_cart.png` | Empty cart art |
| 14 | `assets/images/illustrations/empty_orders.png` | Empty orders art |
| 15 | `lib/core/storage/local_database.dart` | Abstract database interface |
| 16 | `lib/core/storage/local_database_repository.dart` | SharedPreferences implementation |
| 17 | `test/models/app_models_test.dart` | Unit tests |
| 18 | `test/storage/local_database_test.dart` | Unit tests |
| 19 | `test/state/app_state_test.dart` | Unit tests |
| 20 | `test/widgets/screens_test.dart` | Smoke tests |
| 21 | `lib/features/checkout/checkout_screen.dart` | (Optional) Checkout flow |

## Summary of Existing Files to Modify

| # | File | Phase |
|---|------|-------|
| 1 | `pubspec.yaml` | 0.1, 0.3 |
| 2 | `lib/app/app_theme.dart` | 0.2 |
| 3 | `lib/shared/widgets/app_widgets.dart` | 2.1, 2.2, 2.3, 2.4 |
| 4 | `lib/features/onboarding/splash_screen.dart` | 1.1 |
| 5 | `lib/features/onboarding/onboarding_screen.dart` | 1.2 |
| 6 | `lib/features/auth/login_screen.dart` | 1.3 |
| 7 | `lib/features/auth/registration_screen.dart` | 1.4 |
| 8 | `lib/features/home/home_screen.dart` | 1.5 |
| 9 | `lib/features/catalog/catalog_screen.dart` | 1.6 |
| 10 | `lib/features/catalog/medicine_details_screen.dart` | 1.7 |
| 11 | `lib/features/cart/cart_screen.dart` | 1.8 |
| 12 | `lib/features/orders/order_history_screen.dart` | 1.9 |
| 13 | `lib/features/profile/profile_screen.dart` | 1.10 |
| 14 | `lib/core/models/app_state.dart` | 3.3 |
| 15 | `lib/app/cura_cart_app.dart` | 4.1 |
| 16 | `lib/features/shell/app_shell.dart` | 4.3 |

## Execution Order (Recommended)

1. **Phase 0** (Foundation — everything else depends on it)
2. **Phase 2** (Widget improvements — called by screens)
3. **Phase 1** (Screen visual fixes — depends on Phase 2 widgets)
4. **Phase 3** (Data layer — independent of UI, can run in parallel with 1+2)
5. **Phase 4** (Navigation — depends on Phase 1 screens being final)
6. **Phase 5** (Tests — depends on Phases 0-4 being complete)
7. **Phase 6** (Polish — final pass)
