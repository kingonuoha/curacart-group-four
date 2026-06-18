# Non-Technical JSON Handoff

This document defines the JSON files that non-technical contributors can own for Cura Cart. In-app UI text should continue to follow the design references in `docs/Designs/`, so the handoff focuses on data, imagery, offers, business rules, and compliance-sensitive content.

Recommended handoff folder:

```text
docs/data_templates/
  medicines.template.json
  categories.template.json
  media_assets.template.json
  promotions.template.json
  commerce_rules.template.json
  compliance_content.template.json
```

When implementation starts, these templates can be converted into app assets such as:

```text
assets/data/default_database.json
assets/images/medicines/
assets/images/illustrations/
assets/images/brand/
```

## Ownership Areas

### Medicines

Owned by the catalog/content team.

Includes:

- Drug/product names
- Categories
- Manufacturer
- Form and pack size
- Price and currency
- Stock label
- Description
- Dosage/instructions
- Warnings
- Product image references

### Categories

Owned by the product/content team.

Includes:

- Category names
- Display order
- Icon names
- Optional descriptions

### Media Assets

Owned by designers/content contributors.

Includes:

- Product images
- Brand logo
- App icon source
- Onboarding illustration
- Empty cart illustration
- Empty orders illustration
- Profile/avatar placeholders

### Promotions

Owned by product/marketing.

Includes:

- Banner title
- Offer description
- Discount value
- Target category or products
- Start and end dates
- Enabled/disabled status

### Commerce Rules

Owned by business/product.

Includes:

- Currency
- Delivery fee
- Tax rate
- Quantity limits
- Checkout behavior
- Default order status

### Compliance Content

Owned by healthcare/business/legal reviewers.

Includes:

- General medicine disclaimer
- Prescription-only labels
- Dosage disclaimer
- Emergency disclaimer
- Privacy and terms references

## Field Guidelines

- Use stable ids such as `med_paracetamol_500`, not display names, for linking data.
- Use numbers for prices in the smallest practical app unit only if agreed. For now, templates use normal numeric prices like `2500`.
- Use local asset paths, not remote URLs, for app-ready images.
- Keep medical claims conservative and reviewable.
- Keep `enabled` fields so content can be prepared without displaying immediately.

## Content Not Included Here

The following should be taken directly from the design screens unless the product direction changes:

- Button labels
- Screen titles
- Empty-state text
- Auth screen copy
- Navigation labels
- Onboarding copy
- Home greeting style
- Profile menu labels

## Review Checklist

- Every medicine has a category id that exists in `categories.template.json`.
- Every medicine image path exists in `media_assets.template.json`.
- Every price uses the same currency.
- Dosage and warnings are reviewed before release.
- Promotions point to valid category or medicine ids.
- No remote image URLs are required at runtime.
