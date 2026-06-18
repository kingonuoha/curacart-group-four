# Empty Cart Feature Plan

Design reference:

- `docs/Designs/curacare_shopping_cart_empty_state/screen.png`
- `docs/Designs/curacare_shopping_cart_empty_state/code.html`

## Purpose

Provide a friendly empty state when no cart items exist.

## UI Requirements

- Top bar with back button and "My Cart".
- Centered circular cart illustration/icon.
- Title: "Your cart is empty".
- Supporting copy.
- "Start Shopping" secondary button.
- Bottom navigation with Cart selected.

## Behavior

- Show when `cart.items` is empty.
- Start Shopping routes to Catalog.
- Back returns to the previous primary tab or Home.

## Local Data

Reads:

- `cart.items`

Writes:

- None.

## Acceptance Checks

- Empty state appears after clearing cart.
- Start Shopping opens catalog.
