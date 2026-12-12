import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/providers.dart';
import '../core/constants/app_routes.dart';
import '../models/app_user.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/onboarding/onboarding_screen.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/screens/auth/signup_screen.dart';
import '../presentation/screens/auth/forgot_password_screen.dart';
import '../presentation/screens/home/home_shell.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/campaigns/campaign_list_screen.dart';
import '../presentation/screens/campaigns/campaign_detail_screen.dart';
import '../presentation/screens/donate/donate_screen.dart';
import '../presentation/screens/donate/payment_status_screen.dart';
import '../presentation/screens/donations/donation_history_screen.dart';
import '../presentation/screens/favorites/favorites_screen.dart';
import '../presentation/screens/notifications/notifications_screen.dart';
import '../presentation/screens/profile/profile_screen.dart';
import '../presentation/screens/profile/edit_profile_screen.dart';
import '../presentation/screens/settings/settings_screen.dart';
import '../presentation/screens/admin/admin_dashboard_screen.dart';
import '../presentation/screens/admin/manage_campaigns_screen.dart';
import '../presentation/screens/admin/edit_campaign_screen.dart';
import '../presentation/screens/admin/manage_donations_screen.dart';
import '../presentation/screens/admin/manage_users_screen.dart';
import '../presentation/screens/misc/faq_screen.dart';
import '../presentation/screens/misc/about_screen.dart';
import '../presentation/screens/misc/support_screen.dart';
import '../presentation/screens/misc/terms_privacy_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(Ref ref) {
  final refreshNotifier = ValueNotifier(0);
  ref.onDispose(refreshNotifier.dispose);
  ref.listen(authStateProvider, (_, __) => refreshNotifier.value++);
  ref.listen(onboardingSeenProvider, (_, __) => refreshNotifier.value++);
  ref.listen(userProfileProvider, (_, __) => refreshNotifier.value++);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      // Read (not watch) so this provider is not recreated on every auth
      // change; refreshListenable above re-runs the redirect instead.
      final authAsync = ref.read(authStateProvider);
      final onboardingAsync = ref.read(onboardingSeenProvider);
      final userProfileAsync = ref.read(userProfileProvider);
      if (authAsync.isLoading || onboardingAsync.isLoading) {
        return null;
      }
      final authUser = authAsync.asData?.value;
      final onboardingSeen = onboardingAsync.asData?.value ?? false;
      final isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      final isSplash = state.matchedLocation == AppRoutes.splash;
      final isAuthRoute =
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.signup ||
          state.matchedLocation == AppRoutes.forgotPassword;

      if (!onboardingSeen && !isOnboarding) {
        return AppRoutes.onboarding;
      }

      if (authUser == null) {
        if (isAuthRoute || isOnboarding || isSplash) return null;
        return AppRoutes.login;
      }

      final role = userProfileAsync.asData?.value?.role ?? UserRole.donor;
      if (role == UserRole.admin) {
        if (!state.matchedLocation.startsWith('/admin')) {
          return AppRoutes.adminDashboard;
        }
      } else if (state.matchedLocation.startsWith('/admin')) {
        return AppRoutes.home;
      }

      if (isAuthRoute || isOnboarding || isSplash) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.campaignList,
            builder: (context, state) => const CampaignListScreen(),
          ),
          GoRoute(
            path: AppRoutes.donationHistory,
            builder: (context, state) => const DonationHistoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.campaignDetail,
        builder: (context, state) => CampaignDetailScreen(
          campaignId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.donate,
        builder: (context, state) => DonateScreen(
          campaignId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.paymentStatus,
        builder: (context, state) => const PaymentStatusScreen(),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.faq,
        builder: (context, state) => const FaqScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.support,
        builder: (context, state) => const SupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const TermsPrivacyScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.manageCampaigns,
        builder: (context, state) => const ManageCampaignsScreen(),
      ),
      GoRoute(
        path: AppRoutes.editCampaign,
        builder: (context, state) => const EditCampaignScreen(),
      ),
      GoRoute(
        path: AppRoutes.manageDonations,
        builder: (context, state) => const ManageDonationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.manageUsers,
        builder: (context, state) => const ManageUsersScreen(),
      ),
    ],
  );
}
