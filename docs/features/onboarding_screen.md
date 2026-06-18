# Onboarding Screen Feature Plan

Design reference:

- `docs/Designs/curacare_onboarding_slide_2/screen.png`
- `docs/Designs/curacare_onboarding_slide_2/code.html`

## Purpose

Explain the core shopping experience before account access.

## UI Requirements

- Top illustration area using bundled bitmap assets.
- Progress dots with the current step emphasized.
- Title: "Find medicines instantly".
- Supporting copy about browsing, category filtering, and search.
- Primary "Next" button.
- Secondary "Skip" action.

## Behavior

- Support a three-step onboarding flow even though only slide 2 is provided.
- "Next" advances slides; final slide completes onboarding.
- "Skip" completes onboarding immediately.
- Completion routes to login unless a remembered session exists.

## Local Data

Reads:

- `session.isOnboardingComplete`

Writes:

- `session.isOnboardingComplete = true`

## Acceptance Checks

- No bottom navigation.
- Progress indicator reflects active slide.
- Onboarding completion survives app restart.
