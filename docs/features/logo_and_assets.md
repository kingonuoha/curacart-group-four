# Logo And Assets Feature Plan

Design reference:

- `docs/Designs/curacare_icon_logo_teal_square/screen.png`
- `docs/Designs/curacare_icon_logo_teal_square/code.html`
- Illustration assets in `docs/Designs/*/screen.png`

## Purpose

Prepare local visual assets so the app does not depend on remote image URLs.

## UI Requirements

- Teal rounded-square logo with white medical cross.
- Product imagery matching the clean clinical product photos in the references.
- Onboarding and empty-state illustrations bundled as app assets.

## Behavior

- All app UI should render without network access.
- Missing product images should gracefully fall back to a medical icon tile.

## Asset Plan

Create later during implementation:

```text
assets/images/brand/
assets/images/medicines/
assets/images/illustrations/
assets/data/default_database.json
```

## Local Data

Reads:

- `medicine.imageAsset`
- `user.avatarAsset` if introduced later

Writes:

- None.

## Acceptance Checks

- App works offline after install.
- No runtime dependence on external image URLs.
- Logo appears consistently on splash and auth screens.
