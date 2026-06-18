# Cura Cart Implementation Plan

Status: Draft for review before Flutter implementation.

## Product Direction

Cura Cart is a local-first Flutter pharmacy shopping app based on the design references in `docs/Designs/`. The app will use the supplied HTML files as structural references and the PNGs as visual references. No backend will be added. All user input, app state, cart activity, profile data, authentication state, orders, and settings will be stored locally.

The provided design files use the visible name "CuraCare". The implementation should use "Cura Cart" for the app name unless product branding is intentionally kept as CuraCare.

## Scope

Build a mobile-first Flutter app covering:

- Splash screen
- Onboarding
- Login
- Registration
- Home
- Medicine catalog
- Medicine details
- Shopping cart
- Empty cart state
- Order history
- User profile
- Shared bottom navigation
- Shared app theme and local data layer

Out of scope for the first implementation:

- Real backend auth
- Payment gateway integration
- Delivery tracking API
- Remote product image fetching at runtime
- Push notifications
- Medical advice, prescription upload, or regulated checkout flows

## Design System Translation

Use the design system in `docs/Designs/curacare_design_system/DESIGN.md` as the source of truth.

Core visual tokens:

- Primary: `#00526d`
- Primary container: `#1a6b8a`
- Secondary: `#006b54`
- Secondary container: `#72fad1`
- Background/surface: `#f9f9ff`
- Surface lowest: `#ffffff`
- Surface low: `#f0f3ff`
- Outline variant: `#bfc8ce`
- Text: `#111c2c`
- Text muted: `#40484d`
- Error: `#ba1a1a`

Typography:

- Prefer Be Vietnam Pro if bundled or added through `google_fonts`.
- If avoiding remote font dependencies, use Flutter's default sans-serif with matching weights and sizes.
- Normalize the registration and order-history screens to the same typography as the rest of the app, because their PNGs look slightly different from the shared design system.

Component style:

- 48px minimum touch target for primary actions.
- Rounded inputs and buttons, generally 8px to 12px radius.
- Product/detail cards may use 12px to 24px radius where shown in the references.
- Soft borders and low-opacity shadows only.
- Bottom navigation should be persistent on primary app tabs.

## Proposed Flutter Structure

```text
lib/
  main.dart
  app/
    cura_cart_app.dart
    app_router.dart
    app_theme.dart
  core/
    constants/
      app_assets.dart
      app_routes.dart
      app_spacing.dart
    models/
      app_database.dart
      cart_item.dart
      medicine.dart
      order.dart
      user_profile.dart
    storage/
      local_database.dart
      local_database_repository.dart
    utils/
      currency_formatter.dart
      validators.dart
  features/
    auth/
      login_screen.dart
      registration_screen.dart
    onboarding/
      splash_screen.dart
      onboarding_screen.dart
    home/
      home_screen.dart
    catalog/
      catalog_screen.dart
      medicine_details_screen.dart
    cart/
      cart_screen.dart
      empty_cart_view.dart
    orders/
      order_history_screen.dart
    profile/
      profile_screen.dart
    shell/
      app_shell.dart
      bottom_nav_bar.dart
  shared/
    widgets/
      app_icon_button.dart
      app_text_field.dart
      category_chip.dart
      medicine_card.dart
      quantity_stepper.dart
      primary_button.dart
      screen_header.dart
```

## Dependencies

Minimum practical additions:

- `shared_preferences` for durable local state.
- `google_fonts` if Be Vietnam Pro should be loaded through package support.

Optional, only if the app grows:

- `provider`, `riverpod`, or `flutter_bloc` for state management.
- `path_provider` if the app needs writable JSON files rather than key-value persisted JSON strings.

Recommended first pass:

- Use `ChangeNotifier` plus repository classes to keep the app simple.
- Use JSON-serializable Dart model classes with manual `fromJson` and `toJson`.
- Store one full database document as a JSON string in `shared_preferences`, seeded from an asset JSON file.

## Local JSON Database Plan

Default data should be stored as a mimicable database file:

```text
assets/data/default_database.json
```

Runtime local state:

- Load `default_database.json` on first launch.
- Persist mutated state as a JSON string in `shared_preferences`.
- Keep a `schemaVersion` field to support future migrations.
- Add a repository boundary so a backend can replace the local data source later.

Draft database shape:

```json
{
  "schemaVersion": 1,
  "users": [
    {
      "id": "user_001",
      "fullName": "Alex Oladele",
      "email": "alex.oladele@example.com",
      "passwordHash": "demo-local-only",
      "avatarInitials": "AO",
      "rememberMe": true,
      "createdAt": "2026-06-18T00:00:00.000Z"
    }
  ],
  "session": {
    "isOnboardingComplete": false,
    "currentUserId": null
  },
  "medicines": [
    {
      "id": "med_paracetamol_500",
      "name": "Paracetamol 500mg",
      "category": "Pain Relief",
      "form": "Tablet",
      "packSize": "20 Tablets",
      "manufacturer": "GlaxoSmithKline",
      "price": 2500,
      "currency": "NGN",
      "stockStatus": "in_stock",
      "imageAsset": "assets/images/medicines/paracetamol.png",
      "description": "Paracetamol is a common painkiller used to treat aches and pain.",
      "dosage": "Take 1-2 tablets every 4 to 6 hours as needed. Do not exceed 8 tablets in 24 hours.",
      "isPopular": true
    }
  ],
  "categories": [
    { "id": "all", "name": "All", "icon": "apps" },
    { "id": "pain_relief", "name": "Painkillers", "icon": "pill" },
    { "id": "vitamins", "name": "Vitamins", "icon": "medication_liquid" },
    { "id": "antibiotics", "name": "Antibiotics", "icon": "vaccines" },
    { "id": "skincare", "name": "Skincare", "icon": "clean_hands" }
  ],
  "cart": {
    "items": [
      { "medicineId": "med_ibuprofen_400", "quantity": 1 },
      { "medicineId": "med_vitamin_c_1000", "quantity": 2 }
    ]
  },
  "orders": [
    {
      "id": "CC-00123",
      "createdAt": "2026-06-12T10:00:00.000Z",
      "status": "delivered",
      "items": [
        { "medicineId": "med_paracetamol_500", "quantity": 1, "unitPrice": 2500 }
      ],
      "subtotal": 7500,
      "deliveryFee": 0,
      "tax": 0,
      "total": 7500,
      "currency": "NGN"
    }
  ],
  "settings": {
    "darkMode": false,
    "notificationsEnabled": true
  }
}
```

Security note: because there is no backend, login is a local demo experience only. Do not represent local passwords as production-grade authentication. If local account creation is required, store a local-only password hash abstraction and isolate it so real auth can replace it.

## State And Interactions

The app should persist:

- Onboarding completion
- Registered local users
- Current session
- Login "keep me signed in"
- Profile edits
- Dark mode toggle
- Cart additions, removals, quantities, and clear all
- Generated local orders after checkout
- Search and filter state may remain in memory only

Important input handling:

- Validate required auth fields.
- Validate email format.
- Validate password and confirm password match.
- Prevent medicine quantity below 1.
- Prevent quantity above stock or a first-pass max of 10.
- Show empty states when cart or orders are empty.
- Use snackbars or inline messages for add-to-cart, validation errors, logout, and checkout completion.

## Navigation Plan

First-run path:

1. Splash
2. Onboarding if not completed
3. Login or Home depending on saved session

Primary authenticated shell:

- Home
- Catalog
- Cart
- Profile

Secondary routes:

- Medicine details
- Registration
- Order history
- Edit profile
- Notification settings or placeholder
- Help and support placeholder

## Implementation Phases

1. Foundation
   - Fix default Flutter scaffold.
   - Add theme, routes, app shell, shared components, and local database asset.
   - Add basic tests for JSON loading and model serialization.

2. Local Data Layer
   - Implement models and repository.
   - Seed data from `assets/data/default_database.json`.
   - Persist runtime changes through `shared_preferences`.

3. Auth And Onboarding
   - Build splash, onboarding, login, registration.
   - Persist onboarding and session state locally.

4. Shopping Experience
   - Build home, catalog, medicine details, cart, empty cart.
   - Wire search, filters, add-to-cart, quantity changes, clear cart.

5. Orders And Profile
   - Build checkout-to-local-order flow.
   - Build order history and profile settings.
   - Wire dark mode, logout, and profile editing.

6. Polish And Verification
   - Match screenshots.
   - Run `flutter analyze`.
   - Run widget/model tests.
   - Verify small mobile viewport, common Android viewport, and wider tablet width.

## Acceptance Criteria

- App launches without backend or network requirements.
- All screens in the design directory have a corresponding Flutter screen or planned placeholder route.
- App data is seeded from JSON and persisted locally after user interaction.
- Cart survives app restart.
- Registered user and profile edits survive app restart.
- Checkout creates a local order and clears the cart.
- Search and category filters work across medicines.
- Empty cart and empty/no-more-orders states render correctly.
- Design colors, spacing, rounded shape, and navigation match the PNG references closely.

## Decisions Needed Before Implementation

- Should visible branding be "Cura Cart" everywhere, or preserve "CuraCare" from the designs?
- Should product prices use NGN consistently, or keep the mixed USD/NGN shown in the references?
- Should checkout create a completed order immediately, or a processing order?
- Should password handling be demo-only with plain local matching, or local hash abstraction from day one?
