import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/server_config_screen.dart';
import 'screens/register_client_screen.dart';
import 'screens/register_barber_screen.dart';
import 'screens/pending_approval_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/shop_detail_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/booking_confirmation_screen.dart';
import 'screens/my_bookings_screen.dart';
import 'screens/client_profile_screen.dart';
import 'screens/barber_dashboard_screen.dart';
import 'screens/barber_bookings_screen.dart';
import 'screens/my_services_screen.dart';
import 'screens/my_schedule_screen.dart';
import 'screens/barber_profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/notifications_settings_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/help_support_screen.dart';
import 'screens/about_screen.dart';
import 'screens/team_management_screen.dart';
import 'screens/shop_settings_screen.dart';
import 'screens/booking_details_screen.dart';
import 'screens/search_screen.dart';
import 'screens/write_review_screen.dart';
import 'core/theme.dart';

// --- CLIENT NAVIGATION LAYOUT ---
class ClientLayout extends StatelessWidget {
  final Widget child;
  const ClientLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    
    int getIndex() {
      if (location.startsWith('/discover')) return 0;
      if (location.startsWith('/search')) return 1;
      if (location.startsWith('/my-bookings')) return 2;
      if (location.startsWith('/profile')) return 3;
      return 0;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ShadcnTheme.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: getIndex(),
          onTap: (index) {
            switch (index) {
              case 0: context.go('/discover'); break;
              case 1: context.go('/search'); break;
              case 2: context.go('/my-bookings'); break;
              case 3: context.go('/profile'); break;
            }
          },
          selectedItemColor: ShadcnTheme.primary,
          unselectedItemColor: ShadcnTheme.mutedForeground,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(LucideIcons.home, size: 20), label: 'Discover'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.search, size: 20), label: 'Search'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.calendar, size: 20), label: 'Bookings'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.user, size: 20), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

// --- BARBER NAVIGATION LAYOUT ---
class BarberLayout extends StatelessWidget {
  final Widget child;
  const BarberLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    
    int getIndex() {
      if (location.startsWith('/dashboard')) return 0;
      if (location.startsWith('/services')) return 1;
      if (location.startsWith('/schedule')) return 2;
      if (location.startsWith('/barber-profile')) return 3;
      return 0;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: ShadcnTheme.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: getIndex(),
          onTap: (index) {
            switch (index) {
              case 0: context.go('/dashboard'); break;
              case 1: context.go('/services'); break;
              case 2: context.go('/schedule'); break;
              case 3: context.go('/barber-profile'); break;
            }
          },
          selectedItemColor: ShadcnTheme.primary,
          unselectedItemColor: ShadcnTheme.mutedForeground,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(LucideIcons.layoutDashboard, size: 20), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.scissors, size: 20), label: 'Services'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.clock, size: 20), label: 'Schedule'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.user, size: 20), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

// --- ROUTER CONFIGURATION ---

Page<void> premiumPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeOut).animate(animation),
        child: SlideTransition(
          position: animation.drive(
            Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeOutCubic)),
          ),
          child: child,
        ),
      );
    },
  );
}

final router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/splash'),
    GoRoute(path: '/splash', pageBuilder: (c, s) => premiumPage(s, const SplashScreen())),
    GoRoute(path: '/server-config', pageBuilder: (c, s) => premiumPage(s, const ServerConfigScreen())),
    GoRoute(path: '/onboarding', pageBuilder: (c, s) => premiumPage(s, const OnboardingScreen())),
    GoRoute(path: '/login', pageBuilder: (c, s) => premiumPage(s, const LoginScreen())),
    GoRoute(path: '/register-client', pageBuilder: (c, s) => premiumPage(s, const RegisterClientScreen())),
    GoRoute(path: '/register-barber', pageBuilder: (c, s) => premiumPage(s, const RegisterBarberScreen())),
    GoRoute(path: '/pending', pageBuilder: (c, s) => premiumPage(s, const PendingApprovalScreen())),

    // Client Shell
    ShellRoute(
      builder: (c, s, child) => ClientLayout(child: child),
      routes: [
        GoRoute(path: '/discover', pageBuilder: (c, s) => premiumPage(s, const DiscoverScreen())),
        GoRoute(path: '/home', pageBuilder: (c, s) => premiumPage(s, const DiscoverScreen())), // Fallback mapping /home -> discover
        GoRoute(path: '/shop/:id', pageBuilder: (c, s) {
          final id = s.pathParameters['id']!;
          return premiumPage(s, ShopDetailScreen(shopId: id));
        }),
        GoRoute(path: '/book', pageBuilder: (c, s) {
          final extra = s.extra as Map<String, dynamic>? ?? {};
          return premiumPage(s, BookingScreen(args: extra));
        }),
        GoRoute(path: '/booking-success/:id', pageBuilder: (c, s) {
          final id = s.pathParameters['id'] ?? '';
          return premiumPage(s, BookingConfirmationScreen(appointmentId: id));
        }),
        GoRoute(path: '/my-bookings', pageBuilder: (c, s) => premiumPage(s, const MyBookingsScreen())),
        GoRoute(path: '/profile', pageBuilder: (c, s) => premiumPage(s, const ClientProfileScreen())),
        GoRoute(path: '/profile/edit', pageBuilder: (c, s) => premiumPage(s, const EditProfileScreen())),
        GoRoute(path: '/search', pageBuilder: (c, s) => premiumPage(s, const SearchScreen())),
        GoRoute(path: '/favorites', pageBuilder: (c, s) => premiumPage(s, const FavoritesScreen())),
        GoRoute(path: '/settings/notifications', pageBuilder: (c, s) => premiumPage(s, const NotificationSettingsScreen())),
        GoRoute(path: '/settings', pageBuilder: (c, s) => premiumPage(s, const SettingsScreen())),
        GoRoute(path: '/support', pageBuilder: (c, s) => premiumPage(s, const HelpSupportScreen())),
        GoRoute(path: '/about', pageBuilder: (c, s) => premiumPage(s, const AboutScreen())),
        GoRoute(path: '/review/:id', pageBuilder: (c, s) {
          final id = s.pathParameters['id']!;
          final extra = s.extra as Map<String, dynamic>? ?? const {};
          return premiumPage(s, WriteReviewScreen(appointmentId: id, shopName: extra['shopName'] as String?));
        }),
      ],
    ),

    // Barber Shell
    ShellRoute(
      builder: (c, s, child) => BarberLayout(child: child),
      routes: [
        GoRoute(path: '/dashboard', pageBuilder: (c, s) => premiumPage(s, const BarberDashboardScreen())),
        GoRoute(path: '/barber-bookings', pageBuilder: (c, s) => premiumPage(s, const BarberBookingsScreen())),
        GoRoute(path: '/services', pageBuilder: (c, s) => premiumPage(s, const MyServicesScreen())),
        GoRoute(path: '/schedule', pageBuilder: (c, s) => premiumPage(s, const MyScheduleScreen())),
        GoRoute(path: '/barber-profile', pageBuilder: (c, s) => premiumPage(s, const BarberProfileScreen())),
        GoRoute(path: '/barber/team', pageBuilder: (c, s) => premiumPage(s, const TeamManagementScreen())),
        GoRoute(path: '/barber/shop-settings', pageBuilder: (c, s) => premiumPage(s, const ShopSettingsScreen())),
        GoRoute(path: '/barber/booking/:id', pageBuilder: (c, s) {
          final id = s.pathParameters['id']!;
          return premiumPage(s, BookingDetailsScreen(bookingId: id));
        }),
      ],
    ),
  ],
);

