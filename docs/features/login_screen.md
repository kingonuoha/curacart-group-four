# Login Screen Feature Plan

Design reference:

- `docs/Designs/curacare_login_screen/screen.png`
- `docs/Designs/curacare_login_screen/code.html`

## Purpose

Allow a locally registered user or seeded demo user to enter the app.

## UI Requirements

- Centered logo and brand.
- Welcome headline and subtitle.
- Email field with mail icon.
- Password field with lock icon and visibility toggle.
- "Keep me signed in" checkbox.
- "Forgot password?" text action.
- Primary "Sign In" button.
- Register link.

## Behavior

- Validate email and password are present.
- Validate email format.
- Toggle password visibility.
- Match credentials against local users.
- Save current session on success.
- If keep-me-signed-in is checked, preserve session across restart.
- Forgot password can show a local-only informational dialog in v1.

## Local Data

Reads:

- `users`

Writes:

- `session.currentUserId`
- `users[].rememberMe`

## Acceptance Checks

- Shows inline or snackbar errors for invalid input.
- Routes to Home on successful login.
- Routes to Registration through footer link.
- Does not require backend auth.
