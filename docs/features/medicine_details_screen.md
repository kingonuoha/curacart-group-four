# Medicine Details Feature Plan

Design reference:

- `docs/Designs/curacare_medicine_details/screen.png`
- `docs/Designs/curacare_medicine_details/code.html`

## Purpose

Show product detail, dosage guidance, quantity selection, and a clear add-to-cart action.

## UI Requirements

- Top bar with back button, title, and cart icon with badge.
- Product hero card with image.
- Category and stock chips.
- Medicine name, manufacturer, and pack size.
- Total price and quantity stepper.
- About section.
- Dosage section with schedule icon.
- Sticky bottom subtotal and Add to Cart button.

## Behavior

- Quantity starts at 1.
- Minus disabled at quantity 1.
- Plus respects max quantity.
- Subtotal updates immediately.
- Add to Cart merges with an existing cart item.
- Back returns to previous screen.
- Cart icon opens cart.

## Local Data

Reads:

- selected `medicine`
- `cart.items`

Writes:

- `cart.items`

## Acceptance Checks

- Quantity controls update subtotal.
- Add-to-cart persists after app restart.
- Dosage is shown as product information, not medical advice.
