# User Profile Feature Plan

Design reference:

- `docs/Designs/curacare_user_profile/screen.png`
- `docs/Designs/curacare_user_profile/code.html`

## Purpose

Show account identity, settings, local app info, and account/session actions.

## UI Requirements

- Primary-container header with initials avatar, edit badge, full name, and email.
- List group for Edit Profile, My Orders, Notifications, Help & Support.
- Settings group with Dark Mode toggle and App Version.
- Logout action styled as destructive.
- Bottom navigation with Profile selected.

## Behavior

- Edit Profile opens a local edit form or bottom sheet.
- My Orders opens order history.
- Notifications opens a local settings placeholder.
- Help & Support opens local static help content.
- Dark Mode toggles app theme and persists.
- Logout clears current session and routes to Login.

## Local Data

Reads:

- `session.currentUserId`
- `users`
- `settings.darkMode`

Writes:

- `users[]` for profile edits
- `settings.darkMode`
- `session.currentUserId = null` on logout

## Acceptance Checks

- Profile information comes from local user data.
- Dark mode persists across restart.
- Logout requires no backend and returns to Login.
