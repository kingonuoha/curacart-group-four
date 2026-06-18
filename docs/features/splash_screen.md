# Splash Screen Feature Plan

Design reference:

- `docs/Designs/curacare_splash_screen/screen.png`
- `docs/Designs/curacare_splash_screen/code.html`

## Purpose

Introduce the brand, load local JSON state, and route the user to onboarding, login, or the authenticated app shell.

## UI Requirements

- Full-screen primary-container background.
- Centered medical-cross app logo.
- Brand name below the logo.
- Short tagline: "Your pharmacy, simplified" or Cura Cart equivalent.
- Bottom loading spinner styled with the mint accent.

## Behavior

- Initialize local database.
- Check `session.isOnboardingComplete`.
- Check `session.currentUserId` and the saved remember-me state.
- Route after a brief delay or as soon as local initialization completes.

## Local Data

Reads:

- `session.isOnboardingComplete`
- `session.currentUserId`
- `users[].rememberMe`

Writes:

- None during normal launch.

## Acceptance Checks

- Shows no bottom navigation.
- Never requires network access.
- Routes correctly for first launch, logged-out return launch, and remembered logged-in launch.
