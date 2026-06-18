# Home Screen Feature Plan

Design reference:

- `docs/Designs/curacare_home_screen/screen.png`
- `docs/Designs/curacare_home_screen/code.html`

## Purpose

Provide the main shopping entry point with greeting, search, promotion, categories, and popular medicines.

## UI Requirements

- Personalized greeting using the active user's first name.
- Notification icon with unread dot.
- Profile avatar or initials.
- Search field.
- Promotional banner for vitamins.
- Horizontal category chips.
- Popular medicine grid.
- Bottom navigation with Home selected and cart badge.

## Behavior

- Search navigates to or filters catalog results.
- Category chips filter catalog when selected.
- "Shop Now" opens catalog with Vitamins selected.
- "See All" opens catalog.
- Tapping a medicine card opens details.
- Plus button adds one item to cart and updates badge.
- Profile avatar opens profile.

## Local Data

Reads:

- `session.currentUserId`
- `users`
- `medicines`
- `categories`
- `cart.items`

Writes:

- `cart.items` when adding products.

## Acceptance Checks

- Popular medicines are data-driven.
- Cart badge updates immediately.
- Search and category affordances lead to catalog behavior.
- Bottom navigation remains fixed.
