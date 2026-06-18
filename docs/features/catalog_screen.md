# Medicine Catalog Feature Plan

Design reference:

- `docs/Designs/curacare_medicine_catalog/screen.png`
- `docs/Designs/curacare_medicine_catalog/code.html`

## Purpose

Show the complete medicine inventory with search, category filtering, and add-to-cart actions.

## UI Requirements

- Top bar with grid/menu icon, centered "Medicines" title, filter icon.
- Rounded search field.
- Horizontal filter pills.
- Two-column medicine card grid.
- Product image, category badge, name, form/pack size, price, add button.
- Bottom navigation with Catalog selected.

## Behavior

- Search filters by medicine name, category, manufacturer, and form.
- Category chips filter results.
- Filter icon may open a bottom sheet for stock/status/sort in v1.
- Card tap opens details.
- Add button adds one item to cart.
- Empty search results show a helpful empty state.

## Local Data

Reads:

- `medicines`
- `categories`
- `cart.items`

Writes:

- `cart.items`

## Acceptance Checks

- Filtering is instant and local.
- Add-to-cart does not navigate away.
- Cart badge reflects quantity.
- Grid remains usable on narrow mobile widths.
