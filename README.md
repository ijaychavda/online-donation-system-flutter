# Donation Hub

A Flutter donation platform with a clean, light UI. Donors can discover campaigns and give via UPI, Scan & Pay QR, card, net banking, or wallet; admins manage campaigns, users, payment methods, and audit payment history from the same app.

## Highlights

- Clean light design system built on Manrope with an emerald accent (`lib/hub/hub_theme.dart`)
- Donor flows: browse campaigns, donate, Scan & Pay QR, donation history, profile, settings
- Admin flows: admin panel, campaign management, user roles, payment methods, payment audit
- Scan & Pay generates a live UPI QR for mobile `8140999335` (`8140999335@upi` by default) with UTR capture
- Firebase Auth + Cloud Firestore backend with offline-friendly local state
- Responsive layouts for phones and tablets

## Tech Stack

- Flutter / Dart
- Firebase Auth, Cloud Firestore, Firebase Storage
- Riverpod, GoRouter
- Manrope (bundled in `assets/fonts`)

## Project Structure

```
lib/
+-- hub/
|   +-- screens/      # auth, dashboard, campaigns, donations, profile, settings, admin
|   +-- services/     # store, database cache, image service
|   +-- widgets/      # shared drawer, cards, common UI
|   +-- hub_theme.dart
|   +-- hub_utils.dart
|   +-- models.dart
+-- firebase_options.dart
+-- main.dart
```

## Run

1. Install Flutter (stable) and Android tooling.
2. `flutter pub get`
3. `flutter run`
4. `flutter build apk --release` for a release APK.

The app expects the Firebase project configured in `lib/firebase_options.dart`.

## Demo Accounts

- Admin: `admin@donation.com` / `admin123`
- Donor: `demo@donation.com` / `demo123`

## Scan & Pay

The donation sheet generates a dynamic UPI QR from the configured payout UPI. By default it uses mobile `8140999335` and UPI ID `8140999335@upi`. If the bank handle is different (`@ybl`, `@okaxis`, `@paytm`, ...), update it in **Admin -> Payment Methods -> Edit payout UPI**. A real payment only succeeds when that handle is linked to the account.

## Backend

- `firestore_structure.json` documents the collections.
- `firebase_rules_sample.txt` contains sample Firestore security rules.
