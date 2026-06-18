# Shopping Cart Feature Plan

Design reference:

- `docs/Designs/curacare_shopping_cart/screen.png`
- `docs/Designs/curacare_shopping_cart/code.html`

## Purpose

Let users review items, adjust quantities, remove products, and create a local order.

## UI Requirements

- Top bar with back button, "My Cart" title, and "Clear all".
- Cart item cards with image/icon, name, category, pack size, price, delete action, and quantity stepper.
- Order summary card with subtotal, delivery, taxes, and total.
- Sticky bottom "Proceed to Checkout" button.

## Behavior

- Increase/decrease item quantities.
- Remove a single item.
- Clear all with confirmation.
- Recalculate summary after every change.
- Proceed to checkout creates a local order, clears cart, and routes to order history or confirmation.
- If cart is empty, show empty cart state.

## Local Data

Reads:

- `cart.items`
- `medicines`

Writes:

- `cart.items`
- `orders[]` after checkout

## Acceptance Checks

- Totals are computed from local data.
- Removing all items swaps to empty state.
- Checkout works offline and creates a persisted order.
