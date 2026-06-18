# Registration Screen Feature Plan

Design reference:

- `docs/Designs/curacare_registration_screen/screen.png`
- `docs/Designs/curacare_registration_screen/code.html`

## Purpose

Create a local user account for the demo app.

## UI Requirements

- Back button.
- Title and subtitle.
- Full name field.
- Email field.
- Password field with visibility toggle.
- Confirm password field with visibility toggle.
- Primary "Create Account" button pinned near the lower layout.
- Sign-in link.

## Behavior

- Validate all fields are present.
- Validate email format.
- Prevent duplicate local email registration.
- Validate password and confirmation match.
- Create a user with generated id and initials.
- Set the new user as the current session.
- Route to Home after successful registration.

## Local Data

Reads:

- `users`

Writes:

- `users[]`
- `session.currentUserId`

## Acceptance Checks

- User survives app restart.
- Duplicate emails are rejected.
- Password confirmation mismatch is handled.
- Visual typography is normalized with the rest of the app.
