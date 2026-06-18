---
name: CuraCare Design System
colors:
  surface: '#f9f9ff'
  surface-dim: '#cfdaf1'
  surface-bright: '#f9f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f0f3ff'
  surface-container: '#e7eeff'
  surface-container-high: '#dee8ff'
  surface-container-highest: '#d8e3fa'
  on-surface: '#111c2c'
  on-surface-variant: '#40484d'
  inverse-surface: '#263142'
  inverse-on-surface: '#ebf1ff'
  outline: '#70787e'
  outline-variant: '#bfc8ce'
  surface-tint: '#106685'
  primary: '#00526d'
  on-primary: '#ffffff'
  primary-container: '#1a6b8a'
  on-primary-container: '#bce7ff'
  inverse-primary: '#8bcff2'
  secondary: '#006b54'
  on-secondary: '#ffffff'
  secondary-container: '#72fad1'
  on-secondary-container: '#00725a'
  tertiary: '#444d4e'
  on-tertiary: '#ffffff'
  tertiary-container: '#5c6566'
  on-tertiary-container: '#d9e2e3'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#c0e8ff'
  primary-fixed-dim: '#8bcff2'
  on-primary-fixed: '#001e2b'
  on-primary-fixed-variant: '#004d66'
  secondary-fixed: '#72fad1'
  secondary-fixed-dim: '#52ddb5'
  on-secondary-fixed: '#002118'
  on-secondary-fixed-variant: '#00513f'
  tertiary-fixed: '#dbe4e5'
  tertiary-fixed-dim: '#bfc8c9'
  on-tertiary-fixed: '#151d1e'
  on-tertiary-fixed-variant: '#404849'
  background: '#f9f9ff'
  on-background: '#111c2c'
  surface-variant: '#d8e3fa'
typography:
  display-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
  headline-lg-mobile:
    fontFamily: Be Vietnam Pro
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-md:
    fontFamily: Be Vietnam Pro
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Be Vietnam Pro
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Be Vietnam Pro
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Be Vietnam Pro
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Be Vietnam Pro
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  xs: 4px
  sm: 12px
  md: 24px
  lg: 40px
  xl: 64px
  gutter: 20px
  margin-mobile: 16px
  margin-desktop: 80px
---

## Brand & Style
The brand personality is rooted in "Modern Clinical Excellence"—a blend of pharmaceutical precision and empathetic care. The target audience includes health-conscious individuals and patients seeking a frictionless, high-end pharmacy experience. The UI must evoke feelings of trust, cleanliness, and efficiency.

The design style is **Minimalist** with a **Corporate Modern** foundation. It utilizes generous whitespace to reduce cognitive load, which is critical in healthcare contexts. Visual tension is avoided through balanced compositions and a restricted color palette, ensuring the user feels a sense of calm and clarity when managing their health.

## Colors
The palette is designed to be clinical yet inviting.
- **Primary (Deep Teal):** Used for primary actions, branding, and navigation headers. It conveys authority and professional stability.
- **Secondary (Mint Green):** Used as an accent for success states, active health indicators, and subtle highlights. It represents vitality and recovery.
- **Tertiary (Ice Blue):** A very soft wash used for background surfaces and container fills to differentiate sections without using harsh borders.
- **Neutral:** A range of cool grays used for body text and icon outlines to maintain a high-contrast, accessible reading environment.

## Typography
Since Poppins was requested but Be Vietnam Pro is the available contemporary equivalent that captures that friendly yet geometric professional tone, this design system utilizes Be Vietnam Pro. 

The type scale prioritizes legibility for pharmaceutical instructions and dosage information. Headlines use a tighter letter-spacing and heavier weights to establish a clear information hierarchy. Body text is set with generous line heights to ensure long-form medical information is easily digestible.

## Layout & Spacing
The layout follows a **Fluid Grid** model for mobile and a **Fixed Max-Width Grid** (1280px) for desktop. 
- **Mobile:** 4-column system with 16px side margins.
- **Tablet:** 8-column system with 24px side margins.
- **Desktop:** 12-column system with 20px gutters.

Spacing is based on an 8px root scale. High-level sections (like "Your Prescriptions" vs "Shop Categories") should use `lg` (40px) spacing to prevent the interface from feeling cluttered or overwhelming, which is essential for a stress-free healthcare experience.

## Elevation & Depth
To maintain a premium and clean aesthetic, this design system avoids heavy shadows. Instead, it uses **Tonal Layers** and **Soft Ambient Shadows**.

- **Level 0 (Base):** Pure white background.
- **Level 1 (Cards/Containers):** Uses a subtle 1px border in a light neutral tint or a very soft, diffused shadow (Offset: 0, 4px; Blur: 20px; Opacity: 4% Black).
- **Level 2 (Active/Floating):** Used for Modals or Bottom Sheets. Features a more pronounced but still soft shadow to indicate height without adding visual noise.
- **Interaction:** On hover or tap, elements should slightly lift or deepen their tonal fill rather than drastically changing color.

## Shapes
The shape language is "Rounded" to communicate friendliness and approachability. 
- **Buttons and Inputs:** Use a 0.5rem (8px) radius to feel modern and comfortable.
- **Health Cards:** Large cards containing medication details should use `rounded-xl` (1.5rem) to create a soft, protective container feel.
- **Icons:** Should feature rounded terminals and corners to match the UI components.

## Components
- **Buttons:** Primary buttons use a solid Deep Teal fill with white text. Secondary buttons use a Ghost style with a Deep Teal border and text. All buttons have a fixed height of 48px for touch accessibility.
- **Inputs:** Form fields use a light gray border that transitions to Deep Teal on focus. Labels are always visible above the field in `label-md` for clarity.
- **Prescription Cards:** These are the core of the app. They feature a white background, a 1px soft border, and use the Mint Green accent for "Refill Ready" status indicators.
- **Chips:** Used for medication categories (e.g., "Pain Relief," "Vitamin"). These use the Ice Blue tertiary color for the background with Deep Teal text.
- **Progress Indicators:** For prescription tracking, use a stepped progress bar in Mint Green to signify positive forward movement.
- **Lists:** Clean dividers (1px, 5% opacity black) separate list items with a minimum vertical padding of 16px to ensure readability.