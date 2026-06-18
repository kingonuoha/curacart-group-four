# Order History Feature Plan

Design reference:

- `docs/Designs/curacare_order_history/screen.png`
- `docs/Designs/curacare_order_history/code.html`

## Purpose

Show local order history created by checkout and seeded demo orders.

## UI Requirements

- Top app bar with brand and notification affordance.
- Page title "My Orders".
- Order cards with order number, date, item count, status badge, total, and View Details action.
- "No more orders" illustration/state below the list or empty state when no orders exist.
- Bottom navigation, ideally with Orders reachable from Profile or a dedicated tab if the shell is expanded.

## Behavior

- List orders newest first.
- View Details can open a simple local order detail sheet or placeholder in v1.
- "Shop Now" opens catalog.
- Status badge styling for delivered and processing.

## Local Data

Reads:

- `orders`
- `medicines`

Writes:

- None from the list screen.

## Acceptance Checks

- Checkout-created orders appear immediately.
- Empty order list shows a real empty state.
- Currency formatting is consistent with the chosen app currency.
