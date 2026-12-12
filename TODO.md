# Online Donation System Flutter App - Implementation Plan

✅ **Bootstrap complete** (pubspec, main.dart, theme, basic services, placeholder screens, README)

## Current Status
- [x] pubspec.yaml with all deps
- [x] pub get successful
- [x] Basic folder structure
- [x] Placeholder screens (splash, login, home)
- [x] UserModel
- [x] README.md with setup

## TODO Steps

### 1. Fix Dependencies & Code Gen (Priority 1)
- [ ] Run `flutter pub upgrade --major-versions`
- [ ] Run `flutter pub run build_runner build --delete-conflicting-outputs`
- [ ] Verify .g.dart files generated

### 2. Core Fixes (Priority 1)
- [ ] Fix navigation_service.dart provider syntax
- [ ] Update app_router.dart with full routes
- [ ] Fix main.dart providers

### 3. Models (Priority 2)
- [ ] CampaignModel (freezed)
- [ ] DonationModel (freezed)
- [ ] ProfileModel
- [ ] NotificationModel

### 4. Services & Repositories (Priority 2)
- [ ] firestore_service.dart
- [ ] storage_service.dart
- [ ] razorpay_service.dart
- [ ] notification_service.dart
- [ ] repositories/ (campaign_repository.dart, donation_repository.dart)

### 5. Constants & Utils (Priority 3)
- [ ] app_constants.dart (colors, strings, routes)
- [ ] validators.dart
- [ ] ui_utils.dart (snackbars, dialogs)

### 6. UI Screens (Priority 3)
- [ ] Home dashboard with campaigns, stats
- [ ] Campaign listing (search, filter, categories)
- [ ] Campaign detail (gallery, donate CTA)
- [ ] Donate screen (amount selection, message, anonymous)
- [ ] Payment status
- [ ] Donation history
- [ ] Profile / edit profile
- [ ] Notifications list
- [ ] Admin dashboard (stats, campaigns, donations)
- [ ] Admin create/edit campaign
- [ ] Settings, FAQ, about

### 7. Features Integration (Priority 4)
- [ ] Full auth flow with role redirect
- [ ] Campaigns CRUD with images
- [ ] Payment flow (Razorpay + Firestore update)
- [ ] Real-time campaigns list with Riverpod
- [ ] Favorites, donations list
- [ ] Push notifications structure

### 8. Polish & Production (Priority 5)
- [ ] Reusable widgets (campaign_card, amount_selector)
- [ ] Loading/error/empty states everywhere
- [ ] Form validation
- [ ] Dark mode polish
- [ ] Responsive design
- [ ] App icons, splash customization
- [ ] Basic unit tests
- [ ] Firebase security rules sample

### 9. Complete
- [ ] Full app runnable
- [ ] All features per spec

Progress tracked here!

