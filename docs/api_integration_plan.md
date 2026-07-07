# API Integration Plan — Cura Cart

## Overview

Integrate external free APIs into the local-first Cura Cart app to simulate real-world pharmacy functionality without a backend. All APIs are free-tier, most require zero signup. The app remains local-first — API calls supplement dummy data, not replace it.

---

## API Test Results (July 2026)

| API | Status | Response Sample |
|---|---|---|
| OpenFDA | ✅ Working | Drug labels with brand, generic name, manufacturer, dosage, warnings, active/inactive ingredients |
| RxNorm (NIH) | ✅ Working | Clinical drug terms (RXCUI, brand names, dosages, forms, ingredient combos) |
| Open Food Facts | ✅ Working (gzipped) | Supplement/food product data (product name, brands, ingredients, categories) |
| Nominatim OSM | ✅ Working | Pharmacy locations in Lagos with coordinates, full address, bounding box |
| FreeDictionary API | ✅ Working | Drug word definitions, phonetics, part of speech |
| ip-api.com | ✅ Working | IP geolocation: country, city, ISP, lat/lon, timezone |
| GoQR API | ✅ Working | QR code image generation (returns PNG) |
| country.io + flagsapi.com | ✅ Working | Country names + flag images (RestCountries v3 deprecated) |
| NewsAPI | ⏳ Needs signup (free key) | Health/medical news headlines |

---

## Detailed Integration Plan

### 1. OpenFDA — Drug Label Data

**Endpoints:** `https://api.fda.gov/drug/label.json?limit=N&search=...`

**Where:**
- **Medicine Details Screen** (revamp `medicine_details_screen.dart`)
- **Catalog Screen** (revamp `catalog_screen.dart`)

**What it adds:**
- Real drug brand names, generic names, manufacturers replace dummy medicine data
- Dosage instructions, warnings, ingredients, routes of administration
- Active/inactive substance lists

**New components needed:**
- `lib/core/services/openfda_service.dart` — API client class
- `lib/core/models/fda_drug_model.dart` — Model mapping FDA JSON to app Medicine

**Data flow:**
1. On catalog load → fetch from OpenFDA (limit 20, category-based search)
2. Cache results locally in shared_preferences as fallback for offline
3. On medicine detail tap → fetch additional label details by NDC

**Test command:**
```bash
curl "https://api.fda.gov/drug/label.json?limit=3&search=paracetamol"
```

---

### 2. RxNorm (NIH) — Clinical Drug Terminology

**Endpoint:** `https://rxnav.nlm.nih.gov/REST/drugs?name={drug_name}`

**Where:**
- **Medicine Details Screen** (revamp)

**What it adds:**
- Clinical RXCUI identifiers for each medicine
- Active ingredient details with exact milligram amounts
- Drug form (tablet, capsule, solution, etc.)
- Brand-to-generic mapping

**New components needed:**
- `lib/core/services/rxnorm_service.dart` — API client (XML response → Dart model)
- `lib/core/models/rxnorm_model.dart` — Model mapping RxNorm XML to app data

**Note:** Returns XML by default. Use `?format=json` for JSON responses.

**Test command:**
```bash
curl "https://rxnav.nlm.nih.gov/REST/drugs?name=aspirin&format=json"
```

---

### 3. Open Food Facts — Supplements / Nutrition Products

**Endpoint:** `https://world.openfoodfacts.org/api/v2/product/{barcode}.json`

**Where:**
- **Catalog Screen** (new section: "Supplements & Wellness")
- **New Screen: Supplement Details** (or extend Medicine Details)

**What it adds:**
- Supplements, vitamins, nutrition products to catalog
- Ingredient lists, nutrition facts
- Product images, brands, categories

**New screens:**
- `supplement_details_screen.dart` (or reuse medicine_details with flag)

**New components needed:**
- `lib/core/services/openfoodfacts_service.dart`
- `lib/core/models/openfood_product_model.dart`

**Test command:**
```bash
curl -sL "https://world.openfoodfacts.org/api/v2/product/3274080005003.json" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('product',{}).get('product_name',''))"
```

---

### 4. Nominatim OSM — Pharmacy Locator / Address Autocomplete

**Endpoint:** `https://nominatim.openstreetmap.org/search?q={query}&format=json&limit=N`

**Where:**
- **New Screen: Nearby Pharmacies** (map/list view)
- **Checkout / Profile Screen** (revamp) — delivery address autocomplete

**What it adds:**
- Find real pharmacies near a location
- Autocomplete delivery addresses during checkout
- Coordinates for potential map integration

**New screens:**
- `nearby_pharmacies_screen.dart` — List of nearby pharmacies with distance

**New components needed:**
- `lib/core/services/nominatim_service.dart`
- `lib/shared/widgets/pharmacy_list_tile.dart`

**Usage policy note:** Max 1 request/second. Must include a User-Agent header.

**Test command:**
```bash
curl -s -A "CuraCartApp/1.0" "https://nominatim.openstreetmap.org/search?q=pharmacy+Ikeja+Lagos&format=json&limit=3"
```

---

### 5. FreeDictionary API — Medicine Term Definitions

**Endpoint:** `https://api.dictionaryapi.dev/api/v2/entries/en/{word}`

**Where:**
- **Medicine Details Screen** (new "Definition" section below dosage)

**What it adds:**
- Plain-English drug term definitions
- Phonetic pronunciation
- Part of speech

**New components needed:**
- `lib/core/services/dictionary_service.dart`

**Test command:**
```bash
curl "https://api.dictionaryapi.dev/api/v2/entries/en/paracetamol"
```

---

### 6. ip-api.com — Auto-Detect User Location

**Endpoint:** `http://ip-api.com/json/`

**Where:**
- **Splash Screen** (revamp) — detect user country on first launch
- **Home Screen** (revamp) — localize greeting / currency display

**What it adds:**
- Auto-detect country, city, timezone
- Could pre-select Nigerian Naira vs other currency
- No signup, no API key, 45 requests/minute free

**New components needed:**
- `lib/core/services/geolocation_service.dart` (wraps ip-api.com)

**Test command:**
```bash
curl "http://ip-api.com/json/"
```

---

### 7. GoQR API — Prescription QR Codes

**Endpoint:** `https://api.qrserver.com/v1/create-qr-code/?size=150x150&data={text}`

**Where:**
- **Order History / Order Details** (new QR code display)
- **New Screen: Prescription Refill** (generate QR for pharmacy scan)

**What it adds:**
- QR codes for order/prescription refill IDs
- Simulate "scan at pharmacy" workflow

**New screens:**
- `prescription_qr_screen.dart` — Full-screen QR code for scanning

**New components needed:**
- `lib/shared/widgets/qr_code_display.dart` — Wrapper widget

**Test:** Open in browser:
```
https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=Rx-12345
```

---

### 8. NewsAPI — Health News Feed

**Endpoint:** `https://newsapi.org/v2/top-headlines?country=ng&category=health&apiKey={KEY}`

**Where:**
- **Home Screen** (revamp) — add "Health News" horizontal scroll section

**What it adds:**
- Health/medical news headlines with images
- Makes home screen feel alive and dynamic

**New components needed:**
- `lib/core/services/news_service.dart`
- `lib/shared/widgets/news_card.dart` — News article card widget

**Requires:** Free API key from [newsapi.org](https://newsapi.org) (500 req/day free)

---

### 9. country.io + flagsapi.com — Country Data

**Endpoints:**
- `http://country.io/names.json` — Country code → name mapping
- `https://flagsapi.com/{code}/flat/64.png` — Flag image

**Where:**
- **Profile Screen** (revamp) — country flag + name display
- **Registration Screen** (revamp) — country picker with flags

**What it adds:**
- Country selection UI with flag icons
- Region-aware profile settings
- (Replaces deprecated RestCountries v3 API)

**New components needed:**
- `lib/shared/widgets/country_picker.dart` — Dropdown with flags
- `lib/core/services/country_service.dart`

---

## Screens Summary

### New Screens
| Screen | API | Purpose |
|---|---|---|
| `nearby_pharmacies_screen.dart` | Nominatim | List real pharmacies near user location |
| `prescription_qr_screen.dart` | GoQR | Display QR code for prescription refill |
| `supplement_details_screen.dart` | Open Food Facts | Supplement/nutrition product detail view |

### Revamped Screens
| Screen | APIs Added | Changes |
|---|---|---|
| `splash_screen.dart` | ip-api.com | Auto-detect country on first launch |
| `home_screen.dart` | ip-api.com, NewsAPI | Localized greeting + health news carousel |
| `catalog_screen.dart` | OpenFDA, Open Food Facts | Real drug data + supplements section |
| `medicine_details_screen.dart` | OpenFDA, RxNorm, FreeDictionary | Real labels, clinical terms, definitions |
| `cart_screen.dart` | Nominatim | Address autocomplete on checkout |
| `profile_screen.dart` | country.io + flagsapi | Country flag picker |
| `registration_screen.dart` | country.io + flagsapi | Country selection during signup |

### New Components
| Component | File | Used By |
|---|---|---|
| `QRCodeDisplay` | `lib/shared/widgets/qr_code_display.dart` | Prescription QR screen |
| `NewsCard` | `lib/shared/widgets/news_card.dart` | Home screen news carousel |
| `PharmacyListTile` | `lib/shared/widgets/pharmacy_list_tile.dart` | Nearby pharmacies screen |
| `CountryPicker` | `lib/shared/widgets/country_picker.dart` | Profile + Registration |
| `SupplementCard` | `lib/shared/widgets/supplement_card.dart` | Catalog (supplements section) |

### New Services
| Service | File | API |
|---|---|---|
| `OpenFDAService` | `lib/core/services/openfda_service.dart` | OpenFDA |
| `RxNormService` | `lib/core/services/rxnorm_service.dart` | RxNorm NIH |
| `OpenFoodFactsService` | `lib/core/services/openfoodfacts_service.dart` | Open Food Facts |
| `NominatimService` | `lib/core/services/nominatim_service.dart` | Nominatim OSM |
| `DictionaryService` | `lib/core/services/dictionary_service.dart` | FreeDictionary API |
| `GeolocationService` | `lib/core/services/geolocation_service.dart` | ip-api.com |
| `NewsService` | `lib/core/services/news_service.dart` | NewsAPI |
| `CountryService` | `lib/core/services/country_service.dart` | country.io + flagsapi.com |

### New Models
| Model | File | Source |
|---|---|---|
| `FDADrugLabel` | `lib/core/models/fda_drug_model.dart` | OpenFDA |
| `RxNormDrug` | `lib/core/models/rxnorm_model.dart` | RxNorm NIH |
| `OpenFoodProduct` | `lib/core/models/openfood_product_model.dart` | Open Food Facts |
| `PharmacyLocation` | `lib/core/models/pharmacy_location_model.dart` | Nominatim |
| `NewsArticle` | `lib/core/models/news_article_model.dart` | NewsAPI |
| `CountryInfo` | `lib/core/models/country_info_model.dart` | country.io |

---

## Implementation Order (Recommended)

### Phase 1 — No-Signup APIs (tonight)
1. `lib/core/services/openfda_service.dart` + `fda_drug_model.dart`
2. Revamp `catalog_screen.dart` to call OpenFDA on load
3. `lib/core/services/rxnorm_service.dart` + `rxnorm_model.dart`
4. Revamp `medicine_details_screen.dart` with real drug data + definitions

### Phase 2 — Location & Search
5. `lib/core/services/nominatim_service.dart` + `pharmacy_location_model.dart`
6. New screen: `nearby_pharmacies_screen.dart`
7. `lib/core/services/geolocation_service.dart`
8. Revamp `splash_screen.dart` + `home_screen.dart`

### Phase 3 — Extended Features
9. `lib/core/services/openfoodfacts_service.dart` + `openfood_product_model.dart`
10. New screen: `supplement_details_screen.dart`
11. `lib/core/services/country_service.dart` + `country_info_model.dart`
12. Revamp `profile_screen.dart` + `registration_screen.dart`

### Phase 4 — Polish
13. `lib/shared/widgets/qr_code_display.dart`
14. New screen: `prescription_qr_screen.dart`
15. `lib/core/services/news_service.dart` + `news_article_model.dart`
16. `lib/shared/widgets/news_card.dart` → revamp home screen
17. `lib/core/services/dictionary_service.dart` → add definitions to medicine details

---

## Pubspec Dependencies to Add

```yaml
dependencies:
  http: ^1.2.0              # HTTP client for all API calls
  xml: ^6.5.0               # XML parsing for RxNorm (if not using ?format=json)
  cached_network_image: ^3.3.0  # Image caching for news/article images
  flutter_qr_bar_code: ^2.0.0   # Or just use Image.network for GoQR
```

---

## Architecture Note

All API services follow the same pattern:
1. `Future<ResultType> fetch(...)` method
2. Timeout handling (5-10 seconds)
3. Try/catch with fallback to local dummy data on failure
4. Results cached locally so the app still works offline

This keeps the app **local-first** — APIs enhance but never break the core experience.
