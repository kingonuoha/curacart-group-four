# Team Data Workflow Guide

## Complete Database Shape

The entire app database is a single JSON file at `assets/data/default_database.json`. Here is the exact structure with all fields:

```json
{
  "schemaVersion": 1,
  "session": {
    "isOnboardingComplete": false,
    "currentUserId": null
  },
  "settings": {
    "darkMode": false
  },
  "users": [ ... ],
  "categories": [ ... ],
  "medicines": [ ... ],
  "cart": {
    "items": [ ... ]
  },
  "orders": [ ... ]
}
```

---

## Role Ownership

| Role | Owns | Section in JSON |
|---|---|---|
| **Content/Catalog Team** | Drug data, prices, descriptions, dosage | `medicines` |
| **Designers** | Product images, category icons | `medicines[].icon`, plus image files |
| **Product/Business** | Delivery fees, tax rates, cart rules | `orders` (as examples) |
| **QA / Reviewer** | All medical copy (descriptions, dosage) | `medicines[].description`, `medicines[].dosage` |
| **Anyone** | Demo user accounts, sample orders | `users`, `orders` |

---

## Exact JSON Fields (from Dart models)

### `medicines[]` — One object per drug

```json
{
  "id": "med_paracetamol_500",
  "name": "Paracetamol 500mg",
  "categoryId": "pain_relief",
  "category": "Pain Relief",
  "form": "Tablet",
  "packSize": "20 Tablets",
  "manufacturer": "GlaxoSmithKline",
  "price": 2500,
  "stockStatus": "In Stock",
  "description": "Paracetamol is a common painkiller used to treat aches and pain. It can also be used to reduce a high temperature.",
  "dosage": "Take 1-2 tablets every 4 to 6 hours as needed. Do not exceed 8 tablets in 24 hours.",
  "isPopular": false,
  "icon": "medication"
}
```

| Field | Type | Rules | Example |
|---|---|---|---|
| `id` | string | Must be unique. Use `med_[drug]_[strength]` format | `med_paracetamol_500` |
| `name` | string | Display name in catalog | `Paracetamol 500mg` |
| `categoryId` | string | Must match a `categories[].id` value | `pain_relief` |
| `category` | string | Display label (can differ from categoryId) | `Pain Relief` |
| `form` | string | Dosage form | `Tablet`, `Capsule`, `Syrup`, `Cream`, `Inhaler`, `Eye Drops` |
| `packSize` | string | Display string for package size | `20 Tablets`, `30 Capsules`, `200 doses` |
| `manufacturer` | string | Company name | `GlaxoSmithKline` |
| `price` | number (int) | Price in Nigerian Kobo (whole Naira). No decimals, no commas | `2500` means ₦2,500 |
| `stockStatus` | string | One of: `In Stock`, `Low Stock`, `Out of Stock` | `In Stock` |
| `description` | string | 1-3 sentences about the medicine | ... |
| `dosage` | string | Usage instructions | ... |
| `isPopular` | boolean | `true` = shows on Home screen "Popular Medicines" | `false` |
| `icon` | string | Material icon name. See full list below | `medication` |

### Available Icon Values

The app converts these strings to Material icons. These are the only valid values:

| Value | Looks like |
|---|---|
| `medication` | 💊 pill |
| `medication_liquid` | 🧴 bottle |
| `vaccines` | 💉 syringe |
| `clean_hands` | 🧼 hand |
| `air` | 💨 air |
| `healing` | 🩹 bandage |
| `science` | 🔬 science |
| `pill` | tablet |

**Pick the one that fits the drug category best.**

---

### `categories[]` — One object per category

```json
{
  "id": "pain_relief",
  "name": "Painkillers",
  "icon": "pill"
}
```

| Field | Type | Rules |
|---|---|---|
| `id` | string | Stable ID. `medicines[].categoryId` must match this |
| `name` | string | Display name (appears as chip label) |
| `icon` | string | Must be one of the icon values from the table above |

**Current categories in the app:**
- `all` / `All` / `apps`
- `pain_relief` / `Painkillers` / `pill`
- `vitamins` / `Vitamins` / `medication_liquid`
- `antibiotics` / `Antibiotics` / `vaccines`
- `skincare` / `Skincare` / `clean_hands`
- `respiratory` / `Respiratory` / `air`
- `eye_ear` / `Eye & Ear` / `healing`

**To add a new category:** add an object here AND update `medicines[].categoryId` on relevant drugs.

---

### `users[]` — One object per user

```json
{
  "id": "user_001",
  "fullName": "Alex Oladele",
  "email": "alex.oladele@example.com",
  "password": "password",
  "avatarInitials": "AO",
  "rememberMe": true
}
```

| Field | Type | Rules |
|---|---|---|
| `id` | string | Must be unique. Use `user_XXX` format |
| `fullName` | string | User's full display name |
| `email` | string | Used for login. Must be unique |
| `password` | string | Plain text (demo app, not production) |
| `avatarInitials` | string | 1-2 letter initials shown in avatar circle |
| `rememberMe` | boolean | Pre-fills "keep me signed in" checkbox |

---

### `cart` — Single object

```json
{
  "items": [
    { "medicineId": "med_vitamin_c_1000", "quantity": 2 },
    { "medicineId": "med_paracetamol_500", "quantity": 1 }
  ]
}
```

| Field | Type | Rules |
|---|---|---|
| `medicineId` | string | Must match a `medicines[].id` |
| `quantity` | number (int) | Between 1 and 10 |

---

### `orders[]` — One object per order

```json
{
  "id": "CC-00123",
  "createdAt": "2026-06-12T10:00:00.000Z",
  "status": "delivered",
  "items": [
    { "medicineId": "med_paracetamol_500", "quantity": 1, "unitPrice": 2500 },
    { "medicineId": "med_vitamin_c_1000", "quantity": 1, "unitPrice": 12000 }
  ],
  "subtotal": 14500,
  "deliveryFee": 0,
  "tax": 0,
  "total": 14500
}
```

| Field | Type | Rules |
|---|---|---|
| `id` | string | Must be unique. Use `CC-XXXXX` format |
| `createdAt` | string | ISO 8601 timestamp |
| `status` | string | One of: `delivered`, `processing` |
| `items[]` | array | Same shape as cart items, plus `unitPrice` |
| `subtotal` | number (int) | Sum of `qty × unitPrice` for all items |
| `deliveryFee` | number (int) | Currently always `0` |
| `tax` | number (int) | Currently always `0` |
| `total` | number (int) | `subtotal + deliveryFee + tax` |

---

## Workflow Options

### Option 1 — Google Sheets (Non-Technical Team, Recommended)

**Step 1 — Create a sheet with these exact columns:**

```
A          B               C            D              E             F          G              H         I              J              K              L          M
id         name            categoryId   category       form          packSize   manufacturer   price     stockStatus    description    dosage         isPopular  icon
```

**Step 2 — Fill one row per medicine**

Example row:
```
med_paracetamol_500 | Paracetamol 500mg | pain_relief | Pain Relief | Tablet | 20 Tablets | GlaxoSmithKline | 2500 | In Stock | A common painkiller used to treat aches and pain... | Take 1-2 tablets every 4 to 6 hours... | TRUE | medication
```

**Step 3 — Export to JSON**

- **Method A:** [sheet2json.com](https://sheet2json.com) — paste your Google Sheet URL, get JSON
- **Method B:** Google Sheets → File → Download → CSV (.csv), then paste into [csvjson.com](https://csvjson.com) → convert to JSON

**Step 4 — Manual assembly**

Once you have the JSON array of medicines, wrap it in the full database structure:

```json
{
  "schemaVersion": 1,
  "session": { "isOnboardingComplete": false, "currentUserId": null },
  "settings": { "darkMode": false },
  "users": [
    {
      "id": "user_001",
      "fullName": "Alex Oladele",
      "email": "alex.oladele@example.com",
      "password": "password",
      "avatarInitials": "AO",
      "rememberMe": true
    }
  ],
  "categories": [
    { "id": "all", "name": "All", "icon": "apps" },
    { "id": "pain_relief", "name": "Painkillers", "icon": "pill" },
    { "id": "vitamins", "name": "Vitamins", "icon": "medication_liquid" },
    { "id": "antibiotics", "name": "Antibiotics", "icon": "vaccines" },
    { "id": "skincare", "name": "Skincare", "icon": "clean_hands" },
    { "id": "respiratory", "name": "Respiratory", "icon": "air" },
    { "id": "eye_ear", "name": "Eye & Ear", "icon": "healing" }
  ],
  "medicines": [
    ← paste your exported JSON array here
  ],
  "cart": { "items": [] },
  "orders": []
}
```

Then save as `assets/data/default_database.json`.

---

### Option 2 — Direct JSON Editing (Technical Team Members)

Edit `assets/data/default_database.json` directly. Run the app with `flutter run` to see changes after editing the JSON (hot restart needed).

---

### Option 3 — Hybrid (Recommended for This Project)

- **Content team** fills the Google Sheet
- **One person** converts sheet → JSON → merges into the repo
- **Designers** pick the right `icon` value from the table above for each drug (no real images needed yet)

---

## Quick-Start: Your First 5 Medicines

Copy this template and replace the values:

```json
{
  "id": "med_ibuprofen_400",
  "name": "Ibuprofen 400mg",
  "categoryId": "pain_relief",
  "category": "Pain Relief",
  "form": "Tablet",
  "packSize": "24 Tablets",
  "manufacturer": "Pfizer",
  "price": 3500,
  "stockStatus": "In Stock",
  "description": "Ibuprofen is a non-steroidal anti-inflammatory drug used for pain relief and reducing inflammation.",
  "dosage": "Take 1 tablet every 6-8 hours as needed. Do not exceed 3 tablets in 24 hours.",
  "isPopular": true,
  "icon": "medication"
}
```

Repeat for all medicines, making sure:
- Each `id` is unique
- Each `categoryId` exists in the `categories` array
- Prices are whole Naira (integer)

---

## Current Data Inventory

| id | name | Has Real Description? | Has Real Dosage? | Has Correct Icon? |
|---|---|---|---|---|
| `med_paracetamol_500` | Paracetamol 500mg | ✅ Yes | ✅ Yes | ✅ `medication` |
| `med_vitamin_c_1000` | Vitamin C 1000mg | ✅ Yes | ✅ Yes | ✅ `medication_liquid` |
| `med_aspirin_300` | Aspirin 300mg | ⚠️ Generic | ⚠️ Generic | ✅ `vaccines` |
| `med_omega_3` | Omega 3 Fish Oil | ⚠️ Generic | ⚠️ Generic | ✅ `science` |
| `med_amoxicillin_250` | Amoxicillin 250mg | ⚠️ Generic | ⚠️ Generic | ✅ `vaccines` |
| `med_hydrocortisone_1` | Hydrocortisone 1% | ⚠️ Generic | ⚠️ Generic | ✅ `clean_hands` |
| `med_salbutamol_inhaler` | Salbutamol Inhaler | ⚠️ Generic | ⚠️ Generic | ✅ `air` |
| `med_chloramphenicol` | Chloramphenicol | ⚠️ Generic | ⚠️ Generic | ✅ `healing` |

**Need attention:** 6 out of 8 medicines have generic placeholder descriptions and dosage.

---

## Review Checklist (Before Merging)

- [ ] Every medicine `id` is unique
- [ ] Every `categoryId` has a matching entry in `categories`
- [ ] All prices are integers (e.g. `2500`, not `"2500"` or `2,500`)
- [ ] `stockStatus` is exactly `"In Stock"`, `"Low Stock"`, or `"Out of Stock"`
- [ ] `isPopular` is `true` or `false` (no quotes)
- [ ] `icon` is one of the 8 valid values
- [ ] All orders `id` values are unique
- [ ] User emails are unique
- [ ] `avatarInitials` is 1-2 uppercase letters
- [ ] Timestamps use ISO 8601 format: `YYYY-MM-DDTHH:MM:SS.mmmZ`
